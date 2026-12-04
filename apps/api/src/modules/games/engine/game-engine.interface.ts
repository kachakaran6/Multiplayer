export type PlayerMark = 'X' | 'O';
export type MatchOutcome = 'X_WIN' | 'O_WIN' | 'DRAW' | null;
export type MatchLifecycleStatus = 'ACTIVE' | 'COMPLETED';

export interface MoveValidationResult {
  valid: boolean;
  code?: string;
  message?: string;
}

export interface GameEngine<TState, TMove, TPublicState> {
  readonly gameKey: string;
  readonly rulesVersion: number;
  readonly supportedPlayerCount: number;

  validateMove(state: TState, playerMark: PlayerMark, move: TMove): MoveValidationResult;
  applyMove(state: TState, playerMark: PlayerMark, move: TMove): TState;
  getOutcome(state: TState): MatchOutcome;
  serializePublicState(state: TState): TPublicState;
}
