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

def look_ahead(offset: Nat) -> String:
  rotate_left(Nat.mod(offset, 6n), "roygbv")

def wheel_at_total(total: U32) -> String:
  look_ahead(U32.to_nat(U32.mod(total, 6)))

def first_letter(colors: String) -> String:
  match colors:
    case SNil{}:
      ""
    case SCon{head, _}:
      SCon{head, SNil{}}

def current_letter(offset: U32) -> String:
  first_letter(wheel_at_total(offset))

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
      distance = lookup_offset(wheel_at_total(total), SCon{color, SNil{}})
      accumulate_offset(rest, U32.add(total, distance))

def calculate_total_offset(colors: String) -> U32:
  accumulate_offset(colors, 0)

def increment_instruction_count(key: String, entry: Map<&2, U32> & U32) -> Map<&2, U32>:
  (counts, count) = entry
  Map.set(&2, U32, counts, key, U32.add(count, 1))

def count_instructions(instructions: String, counts: Map<&2, U32>) -> Map<&2, U32>:
  match instructions:
    case SNil{}:
      counts
    case SCon{instruction, rest}:
      +key : String = SCon{instruction, SNil{}}
      count_instructions(rest, increment_instruction_count(key, Map.get(U32, 0, counts, key)))

def collect_instructions(instructions: String) -> Map<&2, U32>:
  count_instructions(instructions, Map.new(&2, U32))

def select_farther(take_candidate: Bool, candidate: String & U32, best: String & U32) -> String & U32:
  match take_candidate:
    case True{}:
      candidate
    case False{}:
      best

def farthest_instruction(entries: List<&2, Sigma<&2, &2, String, _ => U32>>, +wheel: String, best: String & U32) -> String & U32:
  match entries:
    case Nil{}:
      best
    case (key, count) <> rest:
      (best_key, +best_distance) = best
      +candidate : String = key
      +distance = lookup_offset(wheel, candidate)
      next = select_farther(
        U32.is_gt(count, 0) && U32.is_gt(distance, best_distance),
        (candidate, distance),
        (best_key, best_distance))
      farthest_instruction(rest, wheel, next)

def move_letter(move: String & U32) -> String:
  (key, _) = move
  key

def biggest_move(current: String, instructions: Map<&2, U32>) -> String:
  wheel = look_ahead(U32.to_nat(lookup_offset(look_ahead(0n), current)))
  move_letter(farthest_instruction(Map.to_list(&2, U32, instructions), wheel, ("", 0)))

def part_one(instructions: String) -> U32:
  calculate_total_offset(instructions)

def spend_instruction(key: String, entry: Map<&2, U32> & U32) -> Map<&2, U32>:
  (counts, count) = entry
  Map.set(&2, U32, counts, key, U32.sub(count, 1))

def total_farthest_moves(steps: Nat, +counts: Map<&2, U32>, +total: U32) -> U32:
  match steps:
    case 0n:
      total
    case 1n+remaining:
      +key = biggest_move(current_letter(total), counts)
      distance = lookup_offset(wheel_at_total(total), key)
      next_counts = spend_instruction(key, Map.get(U32, 1, counts, key))
      total_farthest_moves(remaining, next_counts, U32.add(total, distance))

def part_two(+instructions: String) -> U32:
  total_farthest_moves(String.length(instructions), collect_instructions(instructions), 0)

def print_totals(lines: List<&2, String>) -> IO(Unit):
  match lines:
    case Nil{}:
      IO.die(Unit, 1, "input.txt is empty.")
    case Con{+instructions, _}:
      do IO<Unit>:
        IO.print("Total: " ++ U32.show(part_one(instructions)))
        IO.print("Part 2: " ++ U32.show(part_two(instructions)))

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("./input.txt")
    print_totals(lines)
