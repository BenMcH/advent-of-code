# Advent of Code 2026, Day 1
import Base
import ../resources.bend as Resources

def increment_count(key: String, lookup: Map<&2, U32> & U32) -> Map<&2, U32>:
  (counts, count) = lookup
  Map.set(&2, U32, counts, key, (count + 1 : U32))

def count_into(items: List<&2, U32>, counts: Map<&2, U32>) -> Map<&2, U32>:
  match items:
    case Nil{}:
      counts
    case item <> rest:
      +key = U32.show(item)
      count_into(rest, increment_count(key, Map.get(U32, 0, counts, key)))

def count_items(items: List<&2, U32>) -> Map<&2, U32>:
  count_into(items, Map.new(&2, U32))

type IdCount is Data:
  IdCount{id: U32, count: U32}

def prepend_id_count(id: Maybe<&2, U32>, count: U32, rest: List<&2, IdCount>) -> List<&2, IdCount>:
  match id:
    case None{}:
      rest
    case Some{number}:
      IdCount{number, count} <> rest

def numeric_entries(entries: List<&2, Sigma<&2, &2, String, _ => U32>>) -> List<&2, IdCount>:
  match entries:
    case Nil{}:
      []
    case (key, count) <> rest:
      prepend_id_count(U32.read(key), count, numeric_entries(rest))

def ranks_before(left: IdCount, right: IdCount) -> Bool:
  match left right:
    case IdCount{left_id, +left_count} IdCount{right_id, +right_count}:
      U32.is_gt(left_count, right_count) ||
        (U32.is_eq(left_count, right_count) && U32.is_le(left_id, right_id))

def entry_ids(entries: List<&2, IdCount>) -> List<&2, U32>:
  match entries:
    case Nil{}:
      []
    case IdCount{id, _} <> rest:
      id <> entry_ids(rest)

def top_three(counts: Map<&2, U32>) -> List<&2, U32>:
  entries = numeric_entries(Map.to_list(&2, U32, counts))
  ranked = List.sort(~IdCount, ~ranks_before, entries)
  entry_ids(List.take(&2, IdCount, ranked, 3n))

def least_frequent_first(left: IdCount, right: IdCount) -> Bool:
  match left right:
    case IdCount{left_id, +left_count} IdCount{right_id, +right_count}:
      U32.is_lt(left_count, right_count) ||
        (U32.is_eq(left_count, right_count) && U32.is_le(left_id, right_id))

def bottom_three(counts: Map<&2, U32>) -> List<&2, U32>:
  entries = numeric_entries(Map.to_list(&2, U32, counts))
  ranked = List.sort(~IdCount, ~least_frequent_first, entries)
  entry_ids(List.take(&2, IdCount, ranked, 3n))

def product(items: List<&2, U32>) -> Nat:
  match items:
    case Nil{}:
      1n
    case item <> rest:
      Nat.mul(U32.to_nat(item), product(rest))


# Manually written below

def print_answer(parsed: Maybe<&2, List<&2, U32>>) -> IO(Unit):
  match parsed:
    case None{}:
      IO.die(Unit, 1, "Failed to parse IDs")
    case Some{ids}:
      +counts = count_items(ids)
      top_product = product(top_three(counts))
      bottom_product = product(bottom_three(counts))
      do IO<Unit>:
        IO.print("Top three product: " ++ Nat.show(top_product))
        IO.print("Bottom three product: " ++ Nat.show(bottom_product))

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("input.txt")
    print_answer(Resources.to_u32_list(lines))
