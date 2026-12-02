# Advent of Code 2026, Day 2
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

def rotate_left(steps: Nat, colors: String) -> String:
  match steps colors:
    case 0n colors:
      colors
    case 1n+remaining SNil{}:
      SNil{}
    case 1n+remaining SCon{head, tail}:
      rotate_left(remaining, String.append(tail, SCon{head, SNil{}}))

def look_ahead(offset: U32) -> String:
  rotate_left(U32.to_nat(U32.mod(offset, 6)), "roygbv")

def choose_distance(matches: Bool, distance: U32, later: U32) -> U32:
  match matches:
    case True{}:
      distance
    case False{}:
      later

def find_distance(colors: String, +target: Char, +distance: U32) -> U32:
  match colors:
    case SNil{}:
      0
    case SCon{head, tail}:
      choose_distance(
        Char.is_eq(head, target),
        distance,
        find_distance(tail, target, U32.add(distance, 1)))

def lookup_offset(colors: String, target: String) -> U32:
  match target:
    case SCon{color, SNil{}}:
      find_distance(rotate_left(1n, colors), color, 1)
    case _:
      0

def accumulate_offset(colors: String, +total: U32) -> U32:
  match colors:
    case SNil{}:
      total
    case SCon{color, rest}:
      distance = lookup_offset(look_ahead(total), SCon{color, SNil{}})
      accumulate_offset(rest, U32.add(total, distance))

def calculate_total_offset(colors: String) -> U32:
  accumulate_offset(colors, 0)

def print_total(lines: List<&2, String>) -> IO(Unit):
  match lines:
    case Nil{}:
      IO.die(Unit, 1, "input.txt is empty.")
    case Con{instructions, _}:
      IO.print("Total: " ++ U32.show(calculate_total_offset(instructions)))

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("./input.txt")
    print_total(lines)
