# Advent of Code 2026, Day 4
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

def choose_char(found: Bool, known: Char, next: Unit -> Char) -> Char:
  match found:
    case True{}:
      known
    case False{}:
      next(Unit{})

def continue_match(valid: Bool, next: Unit -> Bool) -> Bool:
  match valid:
    case False{}:
      False{}
    case True{}:
      next(Unit{})

# Read the first known character at a given position in the repeating pattern.
def pattern_slot(rows: String, +period: Nat, +slot: Nat, +index: Nat) -> Char:
  match rows:
    case SNil{}:
      'a'
    case SCon{head, tail}:
      +known = head
      choose_char(Nat.is_eq(Nat.mod(index, period), slot) && Bool.not(Char.is_eq(known, '?')), known, u => pattern_slot(tail, period, slot, 1n+index))

def build_pattern(remaining: Nat, +rows: String, +period: Nat, +slot: Nat) -> String:
  match remaining:
    case 0n:
      ""
    case 1n+rest:
      SCon{pattern_slot(rows, period, slot, 0n), build_pattern(rest, rows, period, 1n+slot)}

# Compare known characters that occupy the same position in a repeat.
def same_slot(rows: String, +known: Char, +period: Nat, countdown: Nat) -> Bool:
  match rows:
    case SNil{}:
      True{}
    case SCon{head, tail}:
      match countdown:
        case 0n:
          +value = head
          continue_match(Char.is_eq(known, '?') || Char.is_eq(value, '?') || Char.is_eq(value, known), u => same_slot(tail, Bool.pick(Char, Char.is_eq(known, '?'), value, known), period, Nat.sub(period, 1n)))
        case 1n+rest:
          same_slot(tail, known, period, rest)

# Check each residue class once. A leading '?' adopts the first known value.
def check_slots(remaining: Nat, rows: String, +period: Nat) -> Bool:
  match remaining rows:
    case 0n _:
      True{}
    case 1n+left SNil{}:
      True{}
    case 1n+left SCon{head, tail}:
      +rest = tail
      continue_match(same_slot(rest, head, period, Nat.sub(period, 1n)), u => check_slots(left, rest, period))

def period_fits(rows: String, +period: Nat) -> Bool:
  check_slots(period, rows, period)

# Test lengths before constructing any pattern strings.
def search_period(fuel: Nat, +rows: String, +period: Nat) -> Nat:
  match fuel:
    case 0n:
      period
    case 1n+rest:
      Bool.pick(Unit -> Nat, period_fits(rows, period), u => period, u => search_period(rest, rows, 1n+period))(Unit{})

def shortest_period(+rows: String) -> Nat:
  search_period(String.length(rows), rows, 1n)

def find_pattern(+rows: String) -> String:
  +period = shortest_period(rows)
  build_pattern(period, rows, period, 0n)

def part_one(xs: List<&2, String>, acc: Nat) -> Nat:
  match xs:
    case Nil{}:
      acc
    case Con{h, t}:
      part_one(t, Nat.add(acc, shortest_period(h)))

def part_two(xs: List<&2, String>) -> Nat:
  input: String = String.join(xs, "")
  part_one([input], 0n)

def main() -> IO(Unit):
  do IO<Unit>:
    +rows : List<&2, String> <- Resources.read_lines("./input.txt")

    IO.print("Part 1: " ++ Nat.show(part_one(rows, 0n)))
    IO.print("Part 2: " ++ Nat.show(part_two(rows)))
