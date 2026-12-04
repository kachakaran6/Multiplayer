import type {
  GameEngine,
  MatchLifecycleStatus,
  MatchOutcome,
  MoveValidationResult,
  PlayerMark,
} from './game-engine.interface';

export const WINNING_LINES: ReadonlyArray<readonly [number, number, number]> = [
  [0, 1, 2],
  [3, 4, 5],
  [6, 7, 8],
  [0, 3, 6],
  [1, 4, 7],
  [2, 5, 8],
  [0, 4, 8],
  [2, 4, 6],
];

export interface TicTacToeState {
  board: string; // 9 chars of '_', 'X', or 'O'
  nextTurn: PlayerMark;
  version: number;
  status: MatchLifecycleStatus;
  outcome: MatchOutcome;
  winningLine: number[];
}

export interface TicTacToeMove {
  cellIndex: number;
  expectedMoveNumber: number;
}

export interface TicTacToePublicState {
  board: string[];
  nextTurn: PlayerMark;
  version: number;
  status: MatchLifecycleStatus;
  outcome: MatchOutcome;
  winningLine: number[];
}

export class TicTacToeEngine implements GameEngine<
  TicTacToeState,
  TicTacToeMove,
  TicTacToePublicState
> {
  readonly gameKey = 'tic-tac-toe';
  readonly rulesVersion = 1;
  readonly supportedPlayerCount = 2;

  createInitialState(): TicTacToeState {
    return {
      board: '_________',
      nextTurn: 'X',
      version: 0,
      status: 'ACTIVE',
      outcome: null,
      winningLine: [],
    };
  }

  validateMove(
    state: TicTacToeState,
    playerMark: PlayerMark,
    move: TicTacToeMove,
  ): MoveValidationResult {
    if (state.status !== 'ACTIVE') {
      return {
        valid: false,
        code: 'MATCH_COMPLETED',
        message: 'This match has already ended.',
      };
    }

    if (move.expectedMoveNumber !== state.version) {
      return {
        valid: false,
        code: 'STALE_MOVE',
        message: 'The board updated before your move. Syncing latest state.',
      };
    }

    if (playerMark !== state.nextTurn) {
      return {
        valid: false,
        code: 'NOT_YOUR_TURN',
        message: "Wait for your opponent's move.",
      };
    }

    if (!Number.isInteger(move.cellIndex) || move.cellIndex < 0 || move.cellIndex > 8) {
      return {
        valid: false,
        code: 'INVALID_CELL',
        message: 'Choose a valid board square.',
      };
    }

    if (state.board[move.cellIndex] !== '_') {
      return {
        valid: false,
        code: 'CELL_OCCUPIED',
        message: 'That square is already taken.',
      };
    }

    return { valid: true };
  }

  applyMove(state: TicTacToeState, playerMark: PlayerMark, move: TicTacToeMove): TicTacToeState {
    const check = this.validateMove(state, playerMark, move);
    if (!check.valid) {
      throw new Error(check.code || 'INVALID_MOVE');
    }

    const chars = state.board.split('');
    chars[move.cellIndex] = playerMark;
    const nextBoard = chars.join('');
    const evaluation = this.evaluateBoard(nextBoard);

    return {
      board: nextBoard,
      nextTurn: playerMark === 'X' ? 'O' : 'X',
      version: state.version + 1,
      status: evaluation.outcome ? 'COMPLETED' : 'ACTIVE',
      outcome: evaluation.outcome,
      winningLine: evaluation.winningLine,
    };
  }

  getOutcome(state: TicTacToeState): MatchOutcome {
    return state.outcome;
  }

  evaluateBoard(board: string): { outcome: MatchOutcome; winningLine: number[] } {
    for (const [a, b, c] of WINNING_LINES) {
      const mark = board[a];
      if (mark !== '_' && mark === board[b] && mark === board[c]) {
        return {
          outcome: mark === 'X' ? 'X_WIN' : 'O_WIN',
          winningLine: [a, b, c],
        };
      }
    }
    if (!board.includes('_')) {
      return { outcome: 'DRAW', winningLine: [] };
    }
    return { outcome: null, winningLine: [] };
  }

  serializePublicState(state: TicTacToeState): TicTacToePublicState {
    return {
      board: state.board.split('').map((c) => (c === '_' ? '' : c)),
      nextTurn: state.nextTurn,
      version: state.version,
      status: state.status,
      outcome: state.outcome,
      winningLine: state.winningLine,
    };
  }
}
