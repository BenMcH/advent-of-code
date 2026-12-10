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
    board: Array<Position> = parse_input(file, 0n, size, [Damaged{} : Position^depth])

    # show_board(size, board)
    #
    IO.print("___")
