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


def count_step(matches: Bool, remaining: U32) -> U32:
  match matches:
    case True{}:
      (1 + remaining : U32)
    case False{}:
      remaining

def count(+x : U32, xs: List<&2, U32>) -> U32:
  match xs:
    case Nil{}:
      0
    case y <> rest:
      count_step(U32.is_eq(x, y), count(x, rest))

law count_items_counts_occurrences:
  for x: U32
  for xs: List<&2, U32>
  {count_for(x, day_1.count_items(xs)) == count(x, xs) : U32}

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

law product_with_empty_arg_is_one:
  {day_1.product([]) == 1n : Nat}

law product_cons:
  for x: U32
  for l: List<&2, U32>
  {day_1.product(x <> l) == Nat.mul(U32.to_nat(x), day_1.product(l)) : Nat}
