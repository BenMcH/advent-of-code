# State Day 1's requirements here once the puzzle is available.
# Import ./main.bend when a law refers to the solver.

import Base
import ./main.bend as day_1

def sample_ids() -> List<&2, U32>:
  [57, 57, 55, 57, 76, 78, 57,
   45, 43, 78, 43, 76, 43, 78,
   57, 45, 57, 76, 43, 43, 76]

def lookup_value(result: Map<&2, U32> & U32) -> U32:
  (counts, count) = result
  count

def count_for(key: U32, counts: Map<&2, U32>) -> U32:
  lookup_value(Map.get(U32, 0, counts, U32.show(key)))


law count_items_counts:
  {count_for(55, day_1.count_items(sample_ids())) == 1 : U32}

law count_items_counts_repeats:
  {count_for(57, day_1.count_items(sample_ids())) == 6 : U32}

law count_items_is_zero_by_default:
  {count_for(321, day_1.count_items(sample_ids())) == 0 : U32}

law top_three_returns_most_common_ids:
  {day_1.top_three(day_1.count_items(sample_ids())) == [57, 43, 76] : List<&2, U32>}

law top_three_returns_most_common_ids_in_order:
  {day_1.top_three(day_1.count_items([1,2,3,3,3,4,4,5,5,5])) == [3, 5, 4]: List<&2, U32>}

law bottom_three_returns_most_common_ids:
  {day_1.bottom_three(day_1.count_items([1,1,1,2,2,3,3,4])) == [4, 2, 3]: List<&2, U32>}

law bottom_three_returns_most_common_ids_in_order:
  {day_1.bottom_three(day_1.count_items(sample_ids())) == [55, 45, 78] : List<&2, U32>}


law product_returns_multiplied_numbers:
  {day_1.product([1,2,3,4]) == 24n : Nat}

law product_multiplies:
  {day_1.product([1,2,3,4]) == 24n : Nat}

law empty_product_returns_1:
  {day_1.product([]) == 1n : Nat}

law duplicate_numbers_included_in_product:
  {day_1.product([2,2]) == 4n : Nat}

law zero_zeros_product:
  {day_1.product([2,2, 0]) == 0n : Nat}
