# Advent of Code 2026, Day 3
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Wall is Data:
  Wall{x: Nat, y: Nat}

def parse_row(row: String, +x: Nat, +y: Nat) -> List<&2, Wall>:
  match row:
    case SNil{}:
      []
    case SCon{'#', rest}:
      Wall{x, y} <> parse_row(rest, 1n+x, y)
    case SCon{_, rest}:
      parse_row(rest, 1n+x, y)

def parse_rows(rows: List<&2, String>, +y: Nat) -> List<&2, Wall>:
  match rows:
    case Nil{}:
      []
    case Con{row, rest}:
      List.append(&2, Wall, parse_row(row, 0n, y), parse_rows(rest, 1n+y))

def parse_input(rows: List<&2, String>) -> List<&2, Wall>:
  parse_rows(rows, 0n)

def has_wall(walls: List<&2, Wall>, +x: Nat, +y: Nat) -> Bool:
  match walls:
    case Nil{}:
      False{}
    case Con{Wall{wx, wy}, rest}:
      (Nat.is_eq(wx, x) && Nat.is_eq(wy, y)) || has_wall(rest, x, y)

def count_if(found: Bool) -> Nat:
  match found:
    case True{}:
      1n
    case False{}:
      0n

def count_bottom_corners(valid_top: Bool, walls: List<&2, Wall>, +x: Nat, +right: Nat, y: Nat) -> Nat:
  match valid_top:
    case False{}:
      0n
    case True{}:
      +bottom = Nat.add(y, Nat.sub(right, x))
      +all = walls
      count_if(has_wall(all, x, bottom) && has_wall(all, right, bottom))

# Each square has exactly one top-left and top-right pair.
def count_top_pairs(candidates: List<&2, Wall>, +walls: List<&2, Wall>, +x: Nat, +y: Nat) -> Nat:
  match candidates:
    case Nil{}:
      0n
    case Con{Wall{+right, row}, rest}:
      Nat.add(
        count_bottom_corners(Nat.is_eq(row, y) && Nat.is_gt(right, x), walls, x, right, y),
        count_top_pairs(rest, walls, x, y))

def count_from_corners(corners: List<&2, Wall>, +walls: List<&2, Wall>) -> Nat:
  match corners:
    case Nil{}:
      0n
    case Con{Wall{x, y}, rest}:
      Nat.add(count_top_pairs(walls, walls, x, y), count_from_corners(rest, walls))

def count_squares(+walls: List<&2, Wall>) -> Nat:
  count_from_corners(walls, walls)

# Start at the unique topmost corner and follow its downward-right edge.
# Rotating (dx, dy) clockwise gives (-dy, dx).
def count_tilted_corners(valid_edge: Bool, +walls: List<&2, Wall>, +x: Nat, +y: Nat, +right: Nat, +row: Nat) -> Nat:
  match valid_edge:
    case False{}:
      0n
    case True{}:
      +dx = Nat.sub(right, x)
      +dy = Nat.sub(row, y)
      count_if(
        has_wall(walls, Nat.sub(x, dy), Nat.add(y, dx)) &&
        has_wall(walls, Nat.sub(right, dy), Nat.add(row, dx)))

def count_tilted_edges(candidates: List<&2, Wall>, +walls: List<&2, Wall>, +x: Nat, +y: Nat) -> Nat:
  match candidates:
    case Nil{}:
      0n
    case Con{Wall{+right, +row}, rest}:
      Nat.add(
        count_tilted_corners(
          Nat.is_gt(right, x) && Nat.is_gt(row, y) && Nat.is_le(Nat.sub(row, y), x),
          walls, x, y, right, row),
        count_tilted_edges(rest, walls, x, y))

def count_tilted_from(corners: List<&2, Wall>, +walls: List<&2, Wall>) -> Nat:
  match corners:
    case Nil{}:
      0n
    case Con{Wall{x, y}, rest}:
      Nat.add(count_tilted_edges(walls, walls, x, y), count_tilted_from(rest, walls))

def count_misaligned_squares(+walls: List<&2, Wall>) -> Nat:
  count_tilted_from(walls, walls)

def count_all_squares(+walls: List<&2, Wall>) -> Nat:
  Nat.add(count_squares(walls), count_misaligned_squares(walls))

def main() -> IO(Unit):
  do IO<Unit>:
    rows : List<&2, String> <- Resources.read_lines("./input.txt")
    +walls : List<&2, Wall> = parse_input(rows)
    IO.print("Part 1: " ++ Nat.show(count_squares(walls)))
    IO.print("Part 2: " ++ Nat.show(count_all_squares(walls)))
