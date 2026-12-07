# Advent of Code 2026, Day 5
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Digit is Data:
  D0{}
  D1{}
  D2{}
  D3{}
  D4{}
  D5{}
  D6{}
  D7{}
  D8{}
  D9{}

def Digit.to_char(d: Digit) -> Char:
  match d:
    case D0{}:
      '0'
    case D1{}:
      '1'
    case D2{}:
      '2'
    case D3{}:
      '3'
    case D4{}:
      '4'
    case D5{}:
      '5'
    case D6{}:
      '6'
    case D7{}:
      '7'
    case D8{}:
      '8'
    case D9{}:
      '9'

def Digit.from_char(c: Char) -> Maybe<&2, Digit>:
  match c:
    case '0':
      Some{D0{}}
    case '1':
      Some{D1{}}
    case '2':
      Some{D2{}}
    case '3':
      Some{D3{}}
    case '4':
      Some{D4{}}
    case '5':
      Some{D5{}}
    case '6':
      Some{D6{}}
    case '7':
      Some{D7{}}
    case '8':
      Some{D8{}}
    case '9':
      Some{D9{}}
    case _:
      None{}

def Digit.to_nat(d: Digit) -> Nat:
  match d:
    case D0{}:
      0n
    case D1{}:
      1n
    case D2{}:
      2n
    case D3{}:
      3n
    case D4{}:
      4n
    case D5{}:
      5n
    case D6{}:
      6n
    case D7{}:
      7n
    case D8{}:
      8n
    case D9{}:
      9n


type Button is Data:
  Append{number: Digit}
  Multiply{number: Digit}
  Divide{number: Digit}
  Replace{from: Digit, to: Digit}
  Oct{}
  Backspace{}


def octify_go(fuel: Nat, qr: Nat & Nat, acc: Nat, +place: Nat) -> Nat:
  match fuel:
    case 0n:
      acc
    case 1n+rest:
      (q, r) = qr
      match q:
        case 0n:
          Nat.add(acc, Nat.mul(r, place))
        case 1n+p:
          next_acc = Nat.add(acc, Nat.mul(r, place))
          octify_go(rest, Nat.divmod(1n+p, 8n), next_acc, Nat.mul(place, 10n))

def octify(+n: Nat) -> Nat:
  # Each division by 8 reduces the remaining positive quotient.
  octify_go(n, Nat.divmod(n, 8n), 0n, 1n)


# Buttons
def append_number(curr: Nat, digit: Digit) -> Nat:
  Nat.add(Nat.mul(curr, 10n), Digit.to_nat(digit))

def multiply_number(curr: Nat, digit: Digit) -> Nat:
  Nat.mul(curr, Digit.to_nat(digit))

def divide_number(curr: Nat, digit: Digit) -> Nat:
  Nat.div(curr, Digit.to_nat(digit))

def replace_number_result(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{x}:
      x

def replace_number(curr: Nat, from: Digit, to: Digit) -> Nat:
  parts = String.split(Nat.show(curr), Digit.to_char(from))
  replacement: String = SCon{Digit.to_char(to), SNil{}}

  m_nat = Nat.read(String.join(parts, replacement))

  replace_number_result(m_nat)

def backspace(curr: Nat) -> Nat:
  Nat.div(curr, 10n)
# End Buttons

# Prep
def keep_char(c: Char, tail: String, remove: Bool) -> String:
  match remove:
    case True{}:
      tail
    case False{}:
      SCon{c, tail}

def remove_sym(str: String) -> String:
  match str:
    case SNil{}:
      SNil{}
    case SCon{+head, tail}:
      keep_char(head, remove_sym(tail), Char.is_eq(head, '[') || Char.is_eq(head, ']'))

def parse_multiply(d: Maybe<&2, Digit>) -> Maybe<&2, Button>:
  match d:
    case Some{x}:
      Some{Multiply{x}}
    case _:
      None{}

def parse_divide(d: Maybe<&2, Digit>) -> Maybe<&2, Button>:
  match d:
    case Some{x}:
      Some{Divide{x}}
    case _:
      None{}

def parse_append(d: Maybe<&2, Digit>) -> Maybe<&2, Button>:
  match d:
    case Some{x}:
      Some{Append{x}}
    case _:
      None{}

def parse_replace(from: Maybe<&2, Digit>, to: Maybe<&2, Digit>) -> Maybe<&2, Button>:
  match from to:
    case Some{a} Some{b}:
      Some{Replace{a, b}}
    case _ _:
      None{}

def parse_button(s: String) -> Maybe<&2, Button>:
  match s:
    case SCon{'*', SCon{c, SNil{}}}:
      parse_multiply(Digit.from_char(c))
    case SCon{'/', SCon{c, SNil{}}}:
      parse_divide(Digit.from_char(c))
    case SCon{c, SNil{}}:
      parse_append(Digit.from_char(c))
    case SCon{'o', SCon{'c', SCon{'t', SNil{}}}}:
      Some{Oct{}}
    case SCon{'b', SCon{'k', SCon{'s', SCon{'p', SNil{}}}}}:
      Some{Backspace{}}
    case SCon{a, SCon{'-', SCon{'>', SCon{b, SNil{}}}}}:
      parse_replace(Digit.from_char(a), Digit.from_char(b))
    case _:
      None{}

def prepend_button(cons: List<&2, Button>, b: Maybe<&2, Button>) -> List<&2, Button>:
  match b:
    case None{}:
      cons
    case Some{b}:
      b <> cons

def parse_buttons(con: List<&2, String>) -> List<&2, Button>:
    match con:
      case Nil{}:
        Nil{}
      case h <> t:
        prepend_button(parse_buttons(t), parse_button(h))

# End Prep

def apply_button(curr: Nat, button: Button) -> Nat:
  match button:
    case Append{n}:
      append_number(curr, n)
    case Multiply{n}:
      multiply_number(curr, n)
    case Divide{n}:
      divide_number(curr, n)
    case Replace{from, to}:
      replace_number(curr, from, to)
    case Oct{}:
      octify(curr)
    case Backspace{}:
      backspace(curr)

def apply_all(+curr: Nat, buttons: List<&2, Button>) -> List<&2, Nat>:
  match buttons:
    case Nil{}:
      Nil{}
    case h <> t:
      apply_button(curr, h) <> apply_all(curr, t)

def advance(displays: List<&2, Nat>, +buttons: List<&2, Button>) -> List<&2, Nat>:
  match displays:
    case Nil{}:
      Nil{}
    case h <> t:
      List.append(&2, Nat, apply_all(h, buttons), advance(t, buttons))

def search(presses: Nat, displays: List<&2, Nat>, +buttons: List<&2, Button>) -> List<&2, Nat>:
  match presses:
    case 0n:
      displays
    case 1n+rest:
      search(rest, advance(displays, buttons), buttons)

def add_if_different(n: Nat, acc: Nat, same: Bool) -> Nat:
  match same:
    case True{}:
      acc
    case False{}:
      Nat.add(n, acc)

def sum_unique_sorted(cons: List<&2, Nat>, acc: Nat) -> Nat:
  match cons:
    case Nil{}:
      acc
    case n <> Nil{}:
      Nat.add(n, acc)
    case +n <> (+next <> tail):
      total = add_if_different(n, acc, Nat.is_eq(n, next))
      sum_unique_sorted(next <> tail, total)

def part_one(buttons: List<&2, Button>) -> Nat:
  results = search(3n, [0n], buttons)
  sorted = List.sort(Nat, Nat.is_ge, results)

  sum_unique_sorted(sorted, 0n)

def record_display_result(n: Nat, fresh: List<&2, Nat>, update: Array<Bool> & Bool) -> Array<Bool> & List<&2, Nat>:
  (visited, already_seen) = update
  match already_seen:
    case True{}:
      (visited, fresh)
    case False{}:
      (visited, n <> fresh)

def record_display(+n: Nat, visited: Array<Bool>, fresh: List<&2, Nat>, in_range: Bool) -> Array<Bool> & List<&2, Nat>:
  match in_range:
    case False{}:
      (visited, fresh)
    case True{}:
      record_display_result(n, fresh, Array.swap(Bool, visited, U32.from_nat(n), True{}))

def record_candidates(candidates: List<&2, Nat>, state: Array<Bool> & List<&2, Nat>) -> Array<Bool> & List<&2, Nat>:
  match candidates:
    case Nil{}:
      state
    case +n <> rest:
      (visited, fresh) = state
      record_candidates(rest, record_display(n, visited, fresh, Nat.is_lt(n, 10000n)))

def reachable_go(fuel: Nat, state: Array<Bool> & List<&2, Nat>, +buttons: List<&2, Button>, seen: List<&2, Nat>) -> List<&2, Nat>:
  match fuel:
    case 0n:
      (visited, frontier) = state
      List.append(&2, Nat, frontier, seen)
    case 1n+rest:
      (visited, frontier) = state
      match frontier:
        case Nil{}:
          seen
        case +h <> +t:
          candidates = advance(h <> t, buttons)
          next = record_candidates(candidates, (visited, Nil{}))
          reachable_go(rest, next, buttons, List.append(&2, Nat, h <> t, seen))

def reachable_displays(buttons: List<&2, Button>) -> List<&2, Nat>:
  # A depth-14 array covers every display from 0 through 9999.
  visited = Array.set(Bool, Array.new(Bool, 14n, False{}), 0, True{})
  reachable_go(10000n, (visited, [0n]), buttons, Nil{})

def sum_displays(displays: List<&2, Nat>, total: U32) -> U32:
  match displays:
    case Nil{}:
      total
    case display <> rest:
      sum_displays(rest, U32.add(total, U32.from_nat(display)))

def part_two(buttons: List<&2, Button>) -> U32:
  # The sum of all displays from 0 through 9999 fits in U32.
  sum_displays(reachable_displays(buttons), 0)

def main() -> IO(Unit):
  do IO<Unit>:
    file: String <- Resources.read("./input.txt")
    line: String = remove_sym(file)

    instructions: List<&2, String> = String.split(line, ' ')
    +buttons: List<&2, Button> = parse_buttons(instructions)

    IO.print(Nat.show(part_one(buttons)))
    IO.print(U32.show(part_two(buttons)))
