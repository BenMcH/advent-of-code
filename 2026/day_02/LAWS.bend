# State Day 2's requirements here once the puzzle is available.
# Import ./main.bend when a law refers to the solver.

import Base
import ./main.bend as main


law look_ahead_with_offset_zero_returns_roygbv:
  {main.look_ahead(0) == "roygbv" : String}

law look_ahead_with_offset_one_returns_oygbvr:
  {main.look_ahead(1) == "oygbvr" : String}

law look_ahead_with_offset_six_returns_roygbv:
  {main.look_ahead(6) == "roygbv" : String}

law lookup_offset_returns_distance:
  {main.lookup_offset(main.look_ahead(0), "o") == 1 : U32}

law lookup_offset_wraps_to_start:
  {main.lookup_offset(main.look_ahead(0), "r") == 6 : U32}

law lookup_offset_uses_rotated_colors:
  {main.lookup_offset(main.look_ahead(1), "r") == 5 : U32}

law calculate_total_offset_simple:
  {main.calculate_total_offset("o") == 1 : U32}

law calculate_total_offset_wraps:
  {main.calculate_total_offset("r") == 6 : U32}

law calculate_total_offset:
  {main.calculate_total_offset("vbgyor") == 30 : U32}
