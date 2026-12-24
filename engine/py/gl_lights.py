import ge_lights

SPECS = [
    dict(name='switch-off', title='SWITCH OFF', tagline='SWITCH OFF EVERY LIGHT IN THE GRID', n=5, pattern='plus', effect='THE CELL AND ITS 4 NEIGHBOURS FLIP.', pal='night',
         desc='The classic: each press flips a cell and the four next to it.'),
    dict(name='cross-lights', title='CROSS LIGHTS', tagline='DIAGONAL PRESSES FLIP THE CORNERS', n=5, pattern='cross', effect='THE CELL AND ITS DIAGONALS FLIP.', pal='violet',
         desc='Each press flips the cell and the four diagonal neighbours. Only half of the board is reachable, so look for the pattern.'),
    dict(name='square-lights', title='SQUARE LIGHTS', tagline='NINE CELLS CHANGE AT ONCE', n=5, pattern='square', effect='A 3X3 SQUARE FLIPS.', pal='sea',
         desc='Each press flips a 3x3 square.', base=4),
    dict(name='ring-lights', title='RING LIGHTS', tagline='THE CENTRE STAYS THE RING FLIPS', n=5, pattern='ring', effect='THE 8 CELLS AROUND IT FLIP.', pal='forest',
         desc='Each press flips the eight cells around the one you press, but not the cell itself.', cols=[3, 5, 2]),
    dict(name='line-lights', title='LINE LIGHTS', tagline='TURN WHOLE ROWS ON AND OFF', n=6, pattern='row', effect='THE WHOLE ROW FLIPS.', pal='gold', cs=3,
         desc='Each press flips an entire row.', base=2, max=10, cols=[7, 1, 2]),
    dict(name='tower-lights', title='TOWER LIGHTS', tagline='WHOLE COLUMNS GO DARK', n=6, pattern='col', effect='THE WHOLE COLUMN FLIPS.', pal='ice', cs=3,
         desc='Each press flips an entire column.', base=2, max=10),
    dict(name='grid-lock', title='GRID LOCK', tagline='ROW AND COLUMN AT ONCE', n=4, pattern='rowcol', effect='ITS ROW AND COLUMN FLIP.', pal='plum', cs=3,
         desc='Each press flips both the row and the column of the cell.', base=3, max=8),
    dict(name='knight-lights', title='KNIGHT LIGHTS', tagline='FLIP THE KNIGHT MOVES', n=6, pattern='knight', effect='THE CELL AND KNIGHT MOVES FLIP.', pal='mint', cs=3,
         desc='Each press flips the cell and the cells a chess knight could reach.', base=3, max=9, slack=6),
    dict(name='three-state-lights', title='TRI LIGHTS', tagline='EACH CELL HAS THREE STATES', n=4, states=3, pattern='plus', effect='CELLS GO ONE STATE FURTHER.', pal='candy', cs=3,
         desc='Cells cycle through three colours; return them all to dark.', base=2, max=8, slack=6),
    dict(name='big-lights', title='BIG LIGHTS', tagline='AN 8X8 BOARD OF LIGHTS', n=8, pattern='plus', effect='THE CELL AND ITS 4 NEIGHBOURS FLIP.', pal='toxic', cs=2,
         desc='A big 8x8 board. Small cells, many presses.', base=5, max=24, slack=8),
    dict(name='diamond-lights', title='DIAMOND LIGHTS', tagline='A WIDE DIAMOND OF NINE CELLS', n=7, pattern='diamond', effect='A DIAMOND OF 9 CELLS FLIPS.', pal='desert', cs=3,
         desc='Each press flips a wide diamond of nine cells.', base=3, max=14, slack=6),
    dict(name='diagonal-lights', title='DIAGONAL LIGHTS', tagline='BOTH DIAGONALS FLIP', n=6, pattern='diag', effect='BOTH DIAGONALS FLIP.', pal='lava', cs=3,
         desc='Each press flips both diagonals through the cell.', base=2, max=10, slack=5),
]


def games():
    return [ge_lights.build(s) for s in SPECS]
