import ./main.bend as Main
import ./LAWS.bend as Laws

def Laws.find_pattern_locates_single_pattern():
  {==}

def Laws.find_pattern_locates_simple_pattern():
  {==}

def Laws.find_pattern_unknown_pattern_returns_a():
  {==}

def Laws.find_pattern_without_unknowns():
  {==}

def Laws.part_one_example():
  {==}


def add_zero(n: Nat) -> {Nat.add(n, 0n) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      %add_zero(p) : {1n+Nat.add(p, 0n) == 1n+_ : Nat}
      {==}

def add_assoc(a: Nat, b: Nat, c: Nat) -> {Nat.add(Nat.add(a, b), c) == Nat.add(a, Nat.add(b, c)) : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      %add_assoc(p, b, c) : {1n+Nat.add(Nat.add(p, b), c) == 1n+_ : Nat}
      {==}

def accumulator_add(xs: List<&2, String>, +a: Nat, +b: Nat) -> {Main.part_one(xs, Nat.add(a, b)) == Nat.add(a, Main.part_one(xs, b)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %accumulator_add(t, a, Nat.add(b, Main.shortest_period(h))) : {Main.part_one(t, Nat.add(Nat.add(a, b), Main.shortest_period(h))) == _ : Nat}
      %add_assoc(a, b, Main.shortest_period(h)) : {Main.part_one(t, Nat.add(Nat.add(a, b), Main.shortest_period(h))) == Main.part_one(t, _) : Nat}
      {==}

def Laws.part_one_adds_patterns_together(xs, x):
  +row = x
  %add_zero(Main.shortest_period(row)) : {Main.part_one(xs, _) == Nat.add(Main.shortest_period(row), Main.part_one(xs, 0n)) : Nat}
  accumulator_add(xs, Main.shortest_period(row), 0n)

def Laws.part_two_concatenates(xs):
  {==}
