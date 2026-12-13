import Base

type Sign is Data:
  Positive{}
  Negative{}

def  Sign.negate(s: Sign) -> Sign:
  match s:
    case Positive{}:
      Negative{}
    case Negative{}:
      Positive{}

type Int is Data:
  Int{n: Nat, positive: Sign}

def Int.with_sign(n: Maybe<&2, Nat>, sign: Sign) -> Maybe<&2, Int>:
  match n:
    case None{}:
      None{}
    case Some{x}:
      Some{Int{x, sign}}

def Int.read(s: String) -> Maybe<&2, Int>:
  match s:
    case SCon{'-', x}:
      Int.with_sign(Nat.read(x), Negative{})
    case SCon{'+', x}:
      Int.with_sign(Nat.read(x), Positive{})
    case x:
      Int.with_sign(Nat.read(x), Positive{})

def Int.show(n: Int) -> String:
  match n:
  case Int{x, Positive{}}:
    Nat.show(x)
  case Int{x, Negative{}}:
    "-"++Nat.show(x)

def Int.add_mixed(pos: Nat, neg: Nat, order: Cmp) -> Int:
  match order:
    case LT{}:
      Int{Nat.sub(neg, pos), Negative{}}
    case EQ{}:
      Int{0n, Positive{}}
    case GT{}:
      Int{Nat.sub(pos, neg), Positive{}}

def Int.add(a: Int, b: Int) -> Int:
  match a b:
    case Int{+x, Positive{}} Int{+y, Positive{}}:
      Int{(x + y : Nat), Positive{}}
    case Int{+x, Negative{}} Int{+y, Negative{}}:
      Int{(x + y : Nat), Negative{}}
    case Int{+x, Positive{}} Int{+y, Negative{}}:
      Int.add_mixed(x, y, Nat.cmp(x, y))
    case Int{+x, Negative{}} Int{+y, Positive{}}:
      Int.add_mixed(y, x, Nat.cmp(y, x))

def Int.negate(n: Int) -> Int:
  match n:
    case Int{n, sign}:
      Int{n, Sign.negate(sign)}


# Both signs of zero represent the same number.
def Int.cmp_nonzero(a: Nat, b: Nat, sa: Sign, sb: Sign) -> Cmp:
  match sa sb:
    case Positive{} Positive{}:
      Nat.cmp(a, b)
    case Negative{} Negative{}:
      Nat.cmp(b, a)
    case Positive{} Negative{}:
      GT{}
    case Negative{} Positive{}:
      LT{}

def Int.cmp_zero(a: Nat, b: Nat, sa: Sign, sb: Sign, az: Bool, bz: Bool) -> Cmp:
  match az bz:
    case True{} True{}:
      EQ{}
    case True{} False{}:
      Int.cmp_nonzero(a, b, Positive{}, sb)
    case False{} True{}:
      Int.cmp_nonzero(a, b, sa, Positive{})
    case False{} False{}:
      Int.cmp_nonzero(a, b, sa, sb)

def Int.cmp(a: Int, b: Int) -> Cmp:
  match a b:
    case Int{+x, sx} Int{+y, sy}:
      Int.cmp_zero(x, y, sx, sy, Nat.is_eq(x, 0n), Nat.is_eq(y, 0n))

def Int.half(value: Int) -> Int:
  match value:
    case Int{n, sign}:
      Int{Nat.div(n, 2n), sign}

def Int.midpoint(a: Int, b: Int) -> Int:
  Int.half(Int.add(a, b))

def Int.min_choose(a: Int, b: Int, order: Cmp) -> Int:
  match order:
    case GT{}: b
    case _: a

def Int.min(+a: Int, +b: Int) -> Int:
  Int.min_choose(a, b, Int.cmp(a, b))

def Int.max_choose(a: Int, b: Int, order: Cmp) -> Int:
  match order:
    case LT{}: b
    case _: a

def Int.max(+a: Int, +b: Int) -> Int:
  Int.max_choose(a, b, Int.cmp(a, b))

def Int.sub(a: Int, b: Int) -> Int:
  Int.add(a, Int.negate(b))

def Int.inc(x: Int) -> Int:
  Int.add(x, Int{1n, Positive{}})

def Int.dec(x: Int) -> Int:
  Int.add(x, Int{1n, Negative{}})
