import { randomUUID } from 'crypto';

type RecordMap = Record<string, Record<string, unknown>>;

export class InMemoryPrismaService {
  users: RecordMap = {};
  guestIdentities: RecordMap = {};
  otpChallenges: RecordMap = {};
  refreshSessions: RecordMap = {};
  gameDefinitions: RecordMap = {
    'tic-tac-toe': {
      key: 'tic-tac-toe',
      displayName: 'Tic Tac Toe',
      enabled: true,
      rankingEnabled: true,
      rulesVersion: 1,
    },
  };
  rooms: RecordMap = {};
  matches: RecordMap = {};
  moves: RecordMap = {};
  ratingEvents: RecordMap = {};

  async isHealthy(): Promise<boolean> {
    return true;
  }

  async $transaction<T>(fn: (tx: this) => Promise<T>): Promise<T> {
    return fn(this);
  }

  private matchesWhere(row: Record<string, unknown>, where?: Record<string, unknown>): boolean {
    if (!where) return true;
    for (const [key, cond] of Object.entries(where)) {
      if (key === 'OR' && Array.isArray(cond)) {
        if (!cond.some((c) => this.matchesWhere(row, c as Record<string, unknown>))) return false;
        continue;
      }
      if (key === 'AND' && Array.isArray(cond)) {
        if (!cond.every((c) => this.matchesWhere(row, c as Record<string, unknown>))) return false;
        continue;
      }
      const val = row[key];
      if (cond === null) {
        if (val !== null && val !== undefined) return false;
      } else if (typeof cond === 'object' && cond !== null && !(cond instanceof Date)) {
        const op = cond as Record<string, unknown>;
        if ('gt' in op && !((val as Date | number) > (op.gt as Date | number))) return false;
        if ('gte' in op && !((val as Date | number) >= (op.gte as Date | number))) return false;
        if ('lt' in op && !((val as Date | number) < (op.lt as Date | number))) return false;
        if ('lte' in op && !((val as Date | number) <= (op.lte as Date | number))) return false;
        if ('in' in op && Array.isArray(op.in) && !op.in.includes(val)) return false;
        if ('not' in op && val === op.not) return false;
      } else if (val !== cond) {
        return false;
      }
    }
    return true;
  }

  private applyData(
    row: Record<string, unknown>,
    data: Record<string, unknown>,
  ): Record<string, unknown> {
    const next = { ...row };
    for (const [k, v] of Object.entries(data)) {
      if (typeof v === 'object' && v !== null && !(v instanceof Date) && 'increment' in v) {
        next[k] = Number(next[k] ?? 0) + Number((v as { increment: number }).increment);
      } else {
        next[k] = v;
      }
    }
    return next;
  }

  private sortRows(
    rows: Record<string, unknown>[],
    orderBy?: Record<string, 'asc' | 'desc'> | Record<string, 'asc' | 'desc'>[],
  ) {
    if (!orderBy) return rows;
    const specs = Array.isArray(orderBy) ? orderBy : [orderBy];
    return [...rows].sort((a, b) => {
      for (const spec of specs) {
        for (const [k, dir] of Object.entries(spec)) {
          const av = a[k] as number | string | Date;
          const bv = b[k] as number | string | Date;
          if (av < bv) return dir === 'asc' ? -1 : 1;
          if (av > bv) return dir === 'asc' ? 1 : -1;
        }
      }
      return 0;
    });
  }

  user = {
    findUnique: async ({ where }: { where: Record<string, unknown> }) => {
      if (where.id) return this.users[String(where.id)] ?? null;
      if (where.email) {
        return Object.values(this.users).find((u) => u.email === where.email) ?? null;
      }
      return null;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const now = new Date();
      const row = { id, createdAt: now, updatedAt: now, ...data };
      this.users[id] = row;
      return row;
    },
    update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => {
      const existing = this.users[where.id];
      if (!existing) throw new Error('User not found');
      const updated = this.applyData({ ...existing, updatedAt: new Date() }, data);
      this.users[where.id] = updated;
      return updated;
    },
  };

  guestIdentity = {
    findUnique: async ({ where }: { where: { id?: string; guestTokenHash?: string } }) => {
      if (where.id) return this.guestIdentities[where.id] ?? null;
      return (
        Object.values(this.guestIdentities).find(
          (g) => g.guestTokenHash === where.guestTokenHash,
        ) ?? null
      );
    },
    findFirst: async ({ where }: { where: Record<string, unknown> }) => {
      return Object.values(this.guestIdentities).find((r) => this.matchesWhere(r, where)) ?? null;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, createdAt: new Date(), ...data };
      this.guestIdentities[id] = row;
      return row;
    },
    update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => {
      const existing = this.guestIdentities[where.id];
      if (!existing) throw new Error('Guest not found');
      const updated = this.applyData(existing, data);
      this.guestIdentities[where.id] = updated;
      return updated;
    },
  };

  otpChallenge = {
    count: async ({ where }: { where: Record<string, unknown> }) => {
      return Object.values(this.otpChallenges).filter((r) => this.matchesWhere(r, where)).length;
    },
    findFirst: async ({
      where,
      orderBy,
    }: {
      where: Record<string, unknown>;
      orderBy?: Record<string, 'asc' | 'desc'>;
    }) => {
      const rows = Object.values(this.otpChallenges).filter((r) => this.matchesWhere(r, where));
      return this.sortRows(rows, orderBy)[0] ?? null;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, attemptCount: 0, consumedAt: null, createdAt: new Date(), ...data };
      this.otpChallenges[id] = row;
      return row;
    },
    update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => {
      const existing = this.otpChallenges[where.id];
      if (!existing) throw new Error('OtpChallenge not found');
      const updated = this.applyData(existing, data);
      this.otpChallenges[where.id] = updated;
      return updated;
    },
    updateMany: async ({
      where,
      data,
    }: {
      where: Record<string, unknown>;
      data: Record<string, unknown>;
    }) => {
      let count = 0;
      for (const [id, row] of Object.entries(this.otpChallenges)) {
        if (this.matchesWhere(row, where)) {
          this.otpChallenges[id] = this.applyData(row, data);
          count++;
        }
      }
      return { count };
    },
  };

  refreshSession = {
    findUnique: async ({
      where,
      include,
    }: {
      where: { tokenHash?: string; id?: string };
      include?: { user?: boolean };
    }) => {
      const row = where.id
        ? (this.refreshSessions[where.id] ?? null)
        : (Object.values(this.refreshSessions).find((r) => r.tokenHash === where.tokenHash) ??
          null);
      if (!row) return null;
      if (include?.user) {
        return { ...row, user: this.users[String(row.userId)] };
      }
      return row;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, revokedAt: null, createdAt: new Date(), ...data };
      this.refreshSessions[id] = row;
      return row;
    },
    updateMany: async ({
      where,
      data,
    }: {
      where: Record<string, unknown>;
      data: Record<string, unknown>;
    }) => {
      let count = 0;
      for (const [id, row] of Object.entries(this.refreshSessions)) {
        if (this.matchesWhere(row, where)) {
          this.refreshSessions[id] = this.applyData(row, data);
          count++;
        }
      }
      return { count };
    },
  };

  gameDefinition = {
    findMany: async ({ where }: { where?: Record<string, unknown> }) => {
      return Object.values(this.gameDefinitions).filter((g) => this.matchesWhere(g, where));
    },
    findUnique: async ({ where }: { where: { key: string } }) => {
      return this.gameDefinitions[where.key] ?? null;
    },
    upsert: async ({
      where,
      update,
      create,
    }: {
      where: { key: string };
      update: Record<string, unknown>;
      create: Record<string, unknown>;
    }) => {
      const existing = this.gameDefinitions[where.key];
      if (existing) {
        const next = this.applyData(existing, update);
        this.gameDefinitions[where.key] = next;
        return next;
      }
      this.gameDefinitions[where.key] = { ...create };
      return this.gameDefinitions[where.key];
    },
  };

  private hydrateRoom(row: Record<string, unknown>, include?: Record<string, unknown>) {
    if (!include) return row;
    const copy: Record<string, unknown> = { ...row };
    if (include.hostUser) {
      copy.hostUser = row.hostUserId ? (this.users[String(row.hostUserId)] ?? null) : null;
    }
    if (include.hostGuest) {
      copy.hostGuest = row.hostGuestId
        ? (this.guestIdentities[String(row.hostGuestId)] ?? null)
        : null;
    }
    if (include.matches) {
      const all = Object.values(this.matches).filter((m) => m.roomId === row.id);
      copy.matches = this.sortRows(all, { startedAt: 'desc' });
    }
    return copy;
  }

  room = {
    findUnique: async ({
      where,
      include,
    }: {
      where: { id?: string; codeHash?: string };
      include?: Record<string, unknown>;
    }) => {
      const row = where.id
        ? (this.rooms[where.id] ?? null)
        : (Object.values(this.rooms).find((r) => r.codeHash === where.codeHash) ?? null);
      if (!row) return null;
      return this.hydrateRoom(row, include);
    },
    create: async ({
      data,
      include,
    }: {
      data: Record<string, unknown>;
      include?: Record<string, unknown>;
    }) => {
      const id = String(data.id ?? randomUUID());
      const now = new Date();
      const row: Record<string, unknown> = {
        id,
        guestUserId: null,
        guestGuestId: null,
        createdAt: now,
        updatedAt: now,
        ...data,
      };
      this.rooms[id] = row;
      return this.hydrateRoom(row, include);
    },
    update: async ({
      where,
      data,
      include,
    }: {
      where: { id: string };
      data: Record<string, unknown>;
      include?: Record<string, unknown>;
    }) => {
      const existing = this.rooms[where.id];
      if (!existing) throw new Error('Room not found');
      const next = this.applyData({ ...existing, updatedAt: new Date() }, data);
      this.rooms[where.id] = next;
      return this.hydrateRoom(next, include);
    },
    updateMany: async ({
      where,
      data,
    }: {
      where: Record<string, unknown>;
      data: Record<string, unknown>;
    }) => {
      let count = 0;
      for (const [id, row] of Object.entries(this.rooms)) {
        if (this.matchesWhere(row, where)) {
          this.rooms[id] = this.applyData({ ...row, updatedAt: new Date() }, data);
          count++;
        }
      }
      return { count };
    },
  };

  match = {
    findUnique: async ({ where }: { where: { id: string } }) => {
      return this.matches[where.id] ?? null;
    },
    findMany: async ({
      where,
      orderBy,
    }: {
      where?: Record<string, unknown>;
      orderBy?: Record<string, 'asc' | 'desc'>;
    }) => {
      const rows = Object.values(this.matches).filter((m) => this.matchesWhere(m, where));
      return this.sortRows(rows, orderBy);
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = {
        id,
        startedAt: new Date(),
        completedAt: null,
        winnerUserId: null,
        result: null,
        ...data,
      };
      this.matches[id] = row;
      return row;
    },
    update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => {
      const existing = this.matches[where.id];
      if (!existing) throw new Error('Match not found');
      const next = this.applyData(existing, data);
      this.matches[where.id] = next;
      return next;
    },
    updateMany: async ({
      where,
      data,
    }: {
      where: Record<string, unknown>;
      data: Record<string, unknown>;
    }) => {
      let count = 0;
      for (const [id, row] of Object.entries(this.matches)) {
        if (this.matchesWhere(row, where)) {
          this.matches[id] = this.applyData(row, data);
          count++;
        }
      }
      return { count };
    },
  };

  move = {
    findUnique: async ({
      where,
    }: {
      where: { matchId_idempotencyKey?: { matchId: string; idempotencyKey: string } };
    }) => {
      if (where.matchId_idempotencyKey) {
        const { matchId, idempotencyKey } = where.matchId_idempotencyKey;
        return (
          Object.values(this.moves).find(
            (m) => m.matchId === matchId && m.idempotencyKey === idempotencyKey,
          ) ?? null
        );
      }
      return null;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, createdAt: new Date(), ...data };
      this.moves[id] = row;
      return row;
    },
  };

  playerGameStats = {
    findUnique: async ({
      where,
    }: {
      where: { userId_gameKey?: { userId: string; gameKey: string }; id?: string };
    }) => {
      if (where.id) return this.playerGameStatsMap[where.id] ?? null;
      if (where.userId_gameKey) {
        const { userId, gameKey } = where.userId_gameKey;
        return (
          Object.values(this.playerGameStatsMap).find(
            (s) => s.userId === userId && s.gameKey === gameKey,
          ) ?? null
        );
      }
      return null;
    },
    findMany: async ({
      where,
      orderBy,
      include,
      skip,
      take,
    }: {
      where?: Record<string, unknown>;
      orderBy?: Record<string, 'asc' | 'desc'> | Record<string, 'asc' | 'desc'>[];
      include?: { user?: boolean };
      skip?: number;
      take?: number;
    }) => {
      const filtered = Object.values(this.playerGameStatsMap).filter((s) =>
        this.matchesWhere(s, where),
      );
      const sorted = this.sortRows(filtered, orderBy);
      const sliced = sorted.slice(skip ?? 0, take !== undefined ? (skip ?? 0) + take : undefined);
      if (include?.user) {
        return sliced.map((row) => ({ ...row, user: this.users[String(row.userId)] ?? null }));
      }
      return sliced;
    },
    count: async ({ where }: { where?: Record<string, unknown> }) => {
      return Object.values(this.playerGameStatsMap).filter((s) => this.matchesWhere(s, where))
        .length;
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, updatedAt: new Date(), ...data };
      this.playerGameStatsMap[id] = row;
      return row;
    },
    update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => {
      const existing = this.playerGameStatsMap[where.id];
      if (!existing) throw new Error('Stats not found');
      const next = this.applyData({ ...existing, updatedAt: new Date() }, data);
      this.playerGameStatsMap[where.id] = next;
      return next;
    },
  };

  private get playerGameStatsMap() {
    return this.playerGameStatsStore;
  }

  private playerGameStatsStore: RecordMap = {};

  ratingEvent = {
    findMany: async ({ where }: { where?: Record<string, unknown> }) => {
      return Object.values(this.ratingEvents).filter((r) => this.matchesWhere(r, where));
    },
    create: async ({ data }: { data: Record<string, unknown> }) => {
      const id = String(data.id ?? randomUUID());
      const row = { id, createdAt: new Date(), ...data };
      this.ratingEvents[id] = row;
      return row;
    },
  };
}
