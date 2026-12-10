# Advent of Code 2026, Day 9
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Position is Data:
  Obstruction{}
  Damaged{}
  Vertical{}
  Horizontal{}
  DownRight{}
  DownLeft{}
  UpRight{}
  UpLeft{}
  Unknown{}

def connects_up(pos: Position) -> Bool:
  match pos:
    case Vertical{}: True{}
    case UpRight{}: True{}
    case UpLeft{}: True{}
    case _: False{}

def connects_down(pos: Position) -> Bool:
  match pos:
    case Vertical{}: True{}
    case DownRight{}: True{}
    case DownLeft{}: True{}
    case _: False{}

def connects_left(pos: Position) -> Bool:
  match pos:
    case Horizontal{}: True{}
    case UpLeft{}: True{}
    case DownLeft{}: True{}
    case _: False{}

def connects_right(pos: Position) -> Bool:
  match pos:
    case Horizontal{}: True{}
    case UpRight{}: True{}
    case DownRight{}: True{}
    case _: False{}

def accepts(neighbor: Position, wanted: Bool, connected: Bool) -> Bool:
  match neighbor:
    case Damaged{}: True{}
    case _: Bool.not(Bool.xor(wanted, connected))

def fits(+shape: Position, +top: Position, +right: Position, +bottom: Position, +left: Position) -> Bool:
  accepts(top, connects_up(shape), connects_down(top)) &&
  accepts(right, connects_right(shape), connects_left(right)) &&
  accepts(bottom, connects_down(shape), connects_up(bottom)) &&
  accepts(left, connects_left(shape), connects_right(left))

def deduce.choose(vertical: Bool, horizontal: Bool, down_right: Bool, down_left: Bool, up_right: Bool, up_left: Bool) -> Position:
  match vertical horizontal down_right down_left up_right up_left:
    case True{} False{} False{} False{} False{} False{}: Vertical{}
    case False{} True{} False{} False{} False{} False{}: Horizontal{}
    case False{} False{} True{} False{} False{} False{}: DownRight{}
    case False{} False{} False{} True{} False{} False{}: DownLeft{}
    case False{} False{} False{} False{} True{} False{}: UpRight{}
    case False{} False{} False{} False{} False{} True{}: UpLeft{}
    case _ _ _ _ _ _: Damaged{}

def deduce(+top: Position, +right: Position, +bottom: Position, +left: Position) -> Position:
  deduce.choose(
    fits(Vertical{}, top, right, bottom, left),
    fits(Horizontal{}, top, right, bottom, left),
    fits(DownRight{}, top, right, bottom, left),
    fits(DownLeft{}, top, right, bottom, left),
    fits(UpRight{}, top, right, bottom, left),
    fits(UpLeft{}, top, right, bottom, left))

def neighbors.top(board: Array<Position>, index: U32, row: U32, size: U32) -> Array<Position> & Position:
  match row:
    case 0:
      (board, Obstruction{})
    case _:
      Array.get(Position, board, U32.sub(index, size))

def neighbors.bottom.at(board: Array<Position>, index: U32, size: U32, last_row: Bool) -> Array<Position> & Position:
  match last_row:
    case True{}: (board, Obstruction{})
    case False{}: Array.get(Position, board, U32.add(index, size))

def neighbors.bottom(board: Array<Position>, index: U32, row: U32, +size: U32) -> Array<Position> & Position:
  neighbors.bottom.at(board, index, size, U32.is_eq(row, U32.sub(size, 1)))

def neighbors.left(board: Array<Position>, index: U32, col: U32) -> Array<Position> & Position:
  match col:
    case 0:
      (board, Obstruction{})
    case _:
      Array.get(Position, board, U32.sub(index, 1))

def neighbors.right.at(board: Array<Position>, index: U32, last_col: Bool) -> Array<Position> & Position:
  match last_col:
    case True{}: (board, Obstruction{})
    case False{}: Array.get(Position, board, U32.add(index, 1))

def neighbors.right(board: Array<Position>, index: U32, col: U32, size: U32) -> Array<Position> & Position:
  neighbors.right.at(board, index, U32.is_eq(col, U32.sub(size, 1)))


def neighbors.finish(pair: Array<Position> & Position, top: Position, right: Position, bottom: Position) -> Array<Position> & List<&2, Position>:
  match pair:
    case Tuple{board, left}: (board, [top, right, bottom, left])

def neighbors.get_left(pair: Array<Position> & Position, index: U32, col: U32, top: Position, right: Position) -> Array<Position> & List<&2, Position>:
  match pair:
    case Tuple{board, bottom}: neighbors.finish(neighbors.left(board, index, col), top, right, bottom)

def neighbors.get_bottom(pair: Array<Position> & Position, +index: U32, row: U32, col: U32, +size: U32, top: Position) -> Array<Position> & List<&2, Position>:
  match pair:
    case Tuple{board, right}: neighbors.get_left(neighbors.bottom(board, index, row, size), index, col, top, right)

def neighbors.get_right(pair: Array<Position> & Position, +index: U32, row: U32, +col: U32, +size: U32) -> Array<Position> & List<&2, Position>:
  match pair:
    case Tuple{board, top}: neighbors.get_bottom(neighbors.right(board, index, col, size), index, row, col, size, top)

def neighbors(board: Array<Position>, +index: U32, size: Nat) -> Array<Position> & List<&2, Position>:
  +size_u32 : U32 = U32.from_nat(size)
  +col = U32.mod(index, size_u32)
  +row = U32.div(index, size_u32)

  neighbors.get_right(neighbors.top(board, index, row, size_u32), index, row, col, size_u32)

def apply_position.write(
  board: Array<Position>, index: U32, result: Position
) -> Array<Position> & Bool:
  match result:
    case Damaged{}: (board, False{})
    case _: (Array.set(Position, board, index, result), True{})

def apply_position.deduce(
  pair: Array<Position> & List<&2, Position>, index: U32
) -> Array<Position> & Bool:
  match pair:
    case Tuple{board, Con{top, Con{right, Con{bottom, Con{left, Nil{}}}}}}:
      apply_position.write(board, index, deduce(top, right, bottom, left))
    case Tuple{board, _}:
      (board, False{})

def apply_position.at(
  pair: Array<Position> & Position, +index: U32, size: Nat
) -> Array<Position> & Bool:
  match pair:
    case Tuple{board, Damaged{}}:
      apply_position.deduce(neighbors(board, index, size), index)
    case Tuple{board, _}:
      (board, False{})

def apply_position(
  board: Array<Position>, +index: U32, size: Nat
) -> Array<Position> & Bool:
  apply_position.at(Array.get(Position, board, index), index, size)

def pass(
  remaining: Nat,
  +index: U32,
  +size: Nat,
  changed: Bool,
  result: Array<Position> & Bool
) -> Array<Position> & Bool:
  match remaining result:
    case 0n Tuple{board, inner_change}:
      (board, Bool.or(changed, inner_change))
    case 1n+remaining Tuple{board, inner_change}:
      pass(remaining, U32.add(index, 1), size, Bool.or(changed, inner_change), apply_position(board, index, size))

def n_pass(fuel: Nat, size: Nat, board: Array<Position>) -> Array<Position> & Bool:
# TODO repeatedly call pass until no fuel or unchanged
  
  
def Position.read(ch: Char) -> Position:
  match ch:
    case '#': Obstruction{}
    case '.': Damaged{}
    case '|': Vertical{}
    case '-': Horizontal{}
    case 'F': DownRight{}
    case '7': DownLeft{}
    case 'L': UpRight{}
    case 'J': UpLeft{}
    case _: Unknown{}

def parse_row(+str: String, +row: Nat, +size: Nat, acc: Array<Position>) -> Array<Position>:
  match str:
    case SNil{}: acc
    case SCon{h, t}:
      parse_row(t, row, size, Array.set(Position, acc, U32.from_nat(Nat.add(Nat.mul(row, size), Nat.sub(size, String.length(str)))), Position.read(h)))

def parse_input(rows: List<&2, String>, +row: Nat, +size: Nat, acc: Array<Position>) -> Array<Position>:
  match rows:
    case Nil{}: acc
    case h <> t:
      parse_input(
        t,
        Nat.add(row, 1n),
        size,
        parse_row(
          h,
          row,
          size,
          acc
        )
      )

def Position.show(pos: Position) -> String:
  match pos:
    case Obstruction{}: "#"
    case Damaged{}: "."
    case Vertical{}: "|"
    case Horizontal{}: "-"
    case DownRight{}: "F"
    case DownLeft{}: "7"
    case UpRight{}: "L"
    case UpLeft{}: "J"
    case Unknown{}: "?"

def show_board.end_row(remainder: Nat) -> IO(Unit):
  match remainder:
    case 0n: IO.write("\n")
    case 1n+_: IO.pure(Unit, Unit{})

def show_board.go(n: Nat, +size: Nat, +index: Nat, pair: Array<Position> & Position) -> IO(Unit):
  match n pair:
    case 0n _:
      IO.pure(Unit, Unit{})
    case 1n+rest Tuple{board, pos}:
      do IO<Unit>:
        IO.write(Position.show(pos))
        show_board.end_row(Nat.mod(Nat.add(index, 1n), size))
        show_board.go(rest, size, Nat.add(index, 1n), Array.get(Position, board, U32.from_nat(Nat.add(index, 1n))))

def show_board(+size: Nat, board: Array<Position>) -> IO(Unit):
  show_board.go(Nat.mul(size, size), size, 0n, Array.get(Position, board, 0))

def main() -> IO(Unit):
  do IO<Unit>:
    +file: List<&2, String> <- Resources.read_lines("./input.txt")
    +size: Nat = List.length(&2, String, file)

    depth: Nat = Nat.mul(2n, Nat.add(1n, U32.log2(U32.from_nat(size))))
    board: Array<Position> = parse_input(file, 0n, size, [Obstruction{} : Position^depth])

    # show_board(size, board)
    #
    IO.print("___")
