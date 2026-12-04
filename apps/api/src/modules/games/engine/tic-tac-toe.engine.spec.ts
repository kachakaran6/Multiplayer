import { TicTacToeEngine, WINNING_LINES } from './tic-tac-toe.engine';

describe('TicTacToeEngine', () => {
  const engine = new TicTacToeEngine();

  it('rejects out-of-turn, occupied, out-of-range, and stale moves', () => {
    let state = engine.createInitialState();
    expect(engine.validateMove(state, 'O', { cellIndex: 0, expectedMoveNumber: 0 })).toEqual(
      expect.objectContaining({ valid: false, code: 'NOT_YOUR_TURN' }),
    );
    expect(engine.validateMove(state, 'X', { cellIndex: 9, expectedMoveNumber: 0 })).toEqual(
      expect.objectContaining({ valid: false, code: 'INVALID_CELL' }),
    );
    expect(engine.validateMove(state, 'X', { cellIndex: 0, expectedMoveNumber: 1 })).toEqual(
      expect.objectContaining({ valid: false, code: 'STALE_MOVE' }),
    );

    state = engine.applyMove(state, 'X', { cellIndex: 0, expectedMoveNumber: 0 });
    expect(engine.validateMove(state, 'O', { cellIndex: 0, expectedMoveNumber: 1 })).toEqual(
      expect.objectContaining({ valid: false, code: 'CELL_OCCUPIED' }),
    );
  });

  it('detects all 8 winning lines for X and O', () => {
    for (const [a, b, c] of WINNING_LINES) {
      const boardChars = Array(9).fill('_');
      boardChars[a] = 'X';
      boardChars[b] = 'X';
      boardChars[c] = 'X';
      const evalX = engine.evaluateBoard(boardChars.join(''));
      expect(evalX.outcome).toBe('X_WIN');
      expect(evalX.winningLine).toEqual([a, b, c]);

      boardChars[a] = 'O';
      boardChars[b] = 'O';
      boardChars[c] = 'O';
      const evalO = engine.evaluateBoard(boardChars.join(''));
      expect(evalO.outcome).toBe('O_WIN');
      expect(evalO.winningLine).toEqual([a, b, c]);
    }
  });

  it('detects draw when all 9 cells fill without a winner', () => {
    // X O X / X O O / O X X
    const moves: Array<{ mark: 'X' | 'O'; cell: number }> = [
      { mark: 'X', cell: 0 },
      { mark: 'O', cell: 1 },
      { mark: 'X', cell: 2 },
      { mark: 'O', cell: 4 },
      { mark: 'X', cell: 3 },
      { mark: 'O', cell: 5 },
      { mark: 'X', cell: 7 },
      { mark: 'O', cell: 6 },
      { mark: 'X', cell: 8 },
    ];

    let state = engine.createInitialState();
    for (const m of moves) {
      state = engine.applyMove(state, m.mark, {
        cellIndex: m.cell,
        expectedMoveNumber: state.version,
      });
    }
    expect(state.status).toBe('COMPLETED');
    expect(state.outcome).toBe('DRAW');
    expect(state.winningLine).toEqual([]);
  });
});
