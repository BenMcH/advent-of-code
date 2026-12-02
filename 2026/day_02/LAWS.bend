# State Day 2's requirements here once the puzzle is available.
# Import ./main.bend when a law refers to the solver.

import Base
import ./main.bend as main


law look_ahead_wraps_indefinitely:
  for n: Nat
  {main.look_ahead(n) == main.look_ahead(Nat.mod(n, 6n)) : String}

law look_ahead_with_offset_zero_returns_roygbv:
  {main.look_ahead(0n) == "roygbv" : String}

law look_ahead_with_offset_one_returns_oygbvr:
  {main.look_ahead(1n) == "oygbvr" : String}

law look_ahead_with_offset_six_returns_roygbv:
  {main.look_ahead(6n) == "roygbv" : String}

def is_wheel_distance(+distance:U32) -> Bool:
  U32.is_ge(distance, 1) && U32.is_le(distance, 6)

law lookup_offset_stays_within_range:
  for n: Nat
  for +color: Char
  for on_wheel: {String.contains("roygbv", SCon{color, SNil{}}) == True{} : Bool}
  {is_wheel_distance(main.lookup_offset(main.look_ahead(n), SCon{color, SNil{}})) == True{} : Bool}

law lookup_offset_returns_distance:
  {main.lookup_offset(main.look_ahead(0n), "o") == 1 : U32}

law lookup_offset_wraps_to_start:
  {main.lookup_offset(main.look_ahead(0n), "r") == 6 : U32}

law lookup_offset_uses_rotated_colors:
  {main.lookup_offset(main.look_ahead(1n), "r") == 5 : U32}

law calculate_total_offset_simple:
  {main.calculate_total_offset("o") == 1 : U32}

law calculate_total_offset_wraps:
  {main.calculate_total_offset("r") == 6 : U32}

law calculate_total_offset:
  {main.calculate_total_offset("vbgyor") == 30 : U32}

def example_instructions() -> Map<&2, U32>:
  Map.from_list(&2, U32, [("r", 4), ("y", 1), ("g", 1), ("b", 1)])


law collect_instructions:
  {main.collect_instructions("rygbrrr") == example_instructions() : Map<&2, U32>}

law current_letter:
  {main.current_letter(0) == "r" : String}

law current_letter_moves:
  {main.current_letter(1) == "o" : String}

law current_letter_wraps:
  {main.current_letter(7) == "o" : String}

law biggest_move:
  {main.biggest_move(main.current_letter(0), example_instructions()) == "r" : String}

law biggest_move_without_reserve:
  {main.biggest_move(main.current_letter(1), example_instructions()) == "r" : String}

law part_two_spends_each_instruction_once:
  {main.part_two("roygbvroygbvroygbv") == 103 : U32}
