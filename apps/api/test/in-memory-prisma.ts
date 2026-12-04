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
  playerGameStats: RecordMap = {};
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
}
