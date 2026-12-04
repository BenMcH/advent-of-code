# State Day 4's requirements here once the puzzle is available.
# Import ./main.bend when a law refers to the solver.
import ./main.bend as main

law find_pattern_locates_single_pattern:
  {main.find_pattern("?b?") == "b" : String}

law find_pattern_locates_simple_pattern:
  {main.find_pattern("?bv") == "vb" : String}

law find_pattern_unknown_pattern_returns_a:
  {main.find_pattern("????") == "a" : String}

law find_pattern_without_unknowns:
  {main.find_pattern("vbv") == "vb" : String}

law part_one_example:
  {main.part_one([
    "rgbrgbrgbr",
    "?rv",
    "o??v???y",
    "??bg?v??",
    "??b?????",
    "???"
  ], 0n) == 16n : Nat}

law part_one_adds_patterns_together:
  for xs: List<&2, String>
  for x: String
  {main.part_one(x <> xs, 0n) == Nat.add(main.part_one([x], 0n), main.part_one(xs, 0n)) : Nat}

law part_two_concatenates:
  for xs: List<&2, String>
  {main.part_two(xs) == main.part_two([String.join(xs, "")]) : Nat}
