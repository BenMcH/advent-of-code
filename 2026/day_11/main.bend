# Advent of Code 2026, Day 10
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Sign is Data:
  Positive{}
  Negative{}

def  Sign.negate(s: Sign) -> Sign:
  match s:
    case Positive{}:
      Negative{}
    case Negative{}:
      Positive{}

type NNat is Data:
  NNat{n: Nat, positive: Sign}

def NNat.with_sign(n: Maybe<&2, Nat>, sign: Sign) -> Maybe<&2, NNat>:
  match n:
    case None{}:
      None{}
    case Some{x}:
      Some{NNat{x, sign}}

def NNat.read(s: String) -> Maybe<&2, NNat>:
  match s:
    case SCon{'-', x}:
      NNat.with_sign(Nat.read(x), Negative{})
    case SCon{'+', x}:
      NNat.with_sign(Nat.read(x), Positive{})
    case x:
      NNat.with_sign(Nat.read(x), Positive{})

def NNat.show(n: NNat) -> String:
  match n:
  case NNat{x, Positive{}}:
    Nat.show(x)
  case NNat{x, Negative{}}:
    "-"++Nat.show(x)

def NNat.add_mixed(pos: Nat, neg: Nat, order: Cmp) -> NNat:
  match order:
    case LT{}:
      NNat{Nat.sub(neg, pos), Negative{}}
    case EQ{}:
      NNat{0n, Positive{}}
    case GT{}:
      NNat{Nat.sub(pos, neg), Positive{}}

def NNat.add(a: NNat, b: NNat) -> NNat:
  match a b:
    case NNat{+x, Positive{}} NNat{+y, Positive{}}:
      NNat{(x + y : Nat), Positive{}}
    case NNat{+x, Negative{}} NNat{+y, Negative{}}:
      NNat{(x + y : Nat), Negative{}}
    case NNat{+x, Positive{}} NNat{+y, Negative{}}:
      NNat.add_mixed(x, y, Nat.cmp(x, y))
    case NNat{+x, Negative{}} NNat{+y, Positive{}}:
      NNat.add_mixed(y, x, Nat.cmp(y, x))

def NNat.negate(n: NNat) -> NNat:
  match n:
    case NNat{n, sign}:
      NNat{n, Sign.negate(sign)}


# Both signs of zero represent the same number.
def NNat.cmp_nonzero(a: Nat, b: Nat, sa: Sign, sb: Sign) -> Cmp:
  match sa sb:
    case Positive{} Positive{}:
      Nat.cmp(a, b)
    case Negative{} Negative{}:
      Nat.cmp(b, a)
    case Positive{} Negative{}:
      GT{}
    case Negative{} Positive{}:
      LT{}

def NNat.cmp_zero(a: Nat, b: Nat, sa: Sign, sb: Sign, az: Bool, bz: Bool) -> Cmp:
  match az bz:
    case True{} True{}:
      EQ{}
    case True{} False{}:
      NNat.cmp_nonzero(a, b, Positive{}, sb)
    case False{} True{}:
      NNat.cmp_nonzero(a, b, sa, Positive{})
    case False{} False{}:
      NNat.cmp_nonzero(a, b, sa, sb)

def NNat.cmp(a: NNat, b: NNat) -> Cmp:
  match a b:
    case NNat{+x, sx} NNat{+y, sy}:
      NNat.cmp_zero(x, y, sx, sy, Nat.is_eq(x, 0n), Nat.is_eq(y, 0n))

type Operation is Data:
  Add{val: NNat}       # acc + val
  Reflect{val: NNat}   # val - acc

type Condition is Data:
  Always{}
  LessThan{val: NNat}
  GreaterThan{val: NNat}

type Instruction is Data:
  Instruction{condition: Condition, operation: Operation}


def Operation.execute(acc: NNat, operation: Operation) -> NNat:
  match operation:
    case Add{val}:
      NNat.add(acc, val)
    case Reflect{val}:
      NNat.add(val, NNat.negate(acc))

def Condition.matches(acc: NNat, condition: Condition) -> Bool:
  match condition:
    case Always{}:
      True{}
    case LessThan{val}:
      Cmp.is_lt(NNat.cmp(acc, val))
    case GreaterThan{val}:
      Cmp.is_gt(NNat.cmp(acc, val))

def Instruction.execute_if(acc: NNat, operation: Operation, applies: Bool) -> NNat:
  match applies:
    case False{}:
      acc
    case True{}:
      Operation.execute(acc, operation)

def Instruction.execute(+acc: NNat, instruction: Instruction) -> NNat:
  match instruction:
    case Instruction{condition, operation}:
      Instruction.execute_if(acc, operation, Condition.matches(acc, condition))

def Operation.from_number(n: Maybe<&2, NNat>, add: Bool) -> Maybe<&2, Operation>:
  match n add:
    case Some{x} True{}:
      Some{Add{x}}
    case Some{x} False{}:
      Some{Reflect{x}}
    case None{} _:
      None{}

def Operation.read_choice(a: String, b: String, add: Bool, reflect: Bool) -> Maybe<&2, Operation>:
  match add reflect:
    case True{} _:
      Operation.from_number(NNat.read(b), True{})
    case False{} True{}:
      Operation.from_number(NNat.read(a), False{})
    case False{} False{}:
      None{}

def Operation.read(+a: String, +op: String, +b: String) -> Maybe<&2, Operation>:
  Operation.read_choice(a, b, String.eq(a, "acc") && String.eq(op, "+"), String.eq(b, "acc") && String.eq(op, "-"))

def Condition.from_signed(n: Maybe<&2, NNat>, less: Bool) -> Maybe<&2, Condition>:
  match n less:
    case Some{x} True{}:
      Some{LessThan{x}}
    case Some{x} False{}:
      Some{GreaterThan{x}}
    case None{} _:
      None{}

def Condition.read_choice(value: String, less: Bool, greater: Bool) -> Maybe<&2, Condition>:
  match less greater:
    case True{} _:
      Condition.from_signed(NNat.read(value), True{})
    case False{} True{}:
      Condition.from_signed(NNat.read(value), False{})
    case False{} False{}:
      None{}

def Instruction.combine(op: Maybe<&2, Operation>, condition: Maybe<&2, Condition>) -> Maybe<&2, Instruction>:
  match op condition:
    case Some{x} Some{c}:
      Some{Instruction{c, x}}
    case _ _:
      None{}

def Instruction.read_unconditional(a: String, op: String, b: String, valid: Bool) -> Maybe<&2, Instruction>:
  match valid:
    case True{}:
      Instruction.combine(Operation.read(a, op, b), Some{Always{}})
    case False{}:
      None{}

def Instruction.read_conditional(a: String, op: String, b: String, +cmp: String, value: String, valid: Bool) -> Maybe<&2, Instruction>:
  match valid:
    case True{}:
      Instruction.combine(Operation.read(a, op, b), Condition.read_choice(value, String.eq(cmp, "<"), String.eq(cmp, ">")))
    case False{}:
      None{}

def Instruction.read_words(words: List<&2, String>) -> Maybe<&2, Instruction>:
  match words:
    case lhs <> eq <> a <> op <> b <> Nil{}:
      Instruction.read_unconditional(a, op, b, String.eq(lhs, "acc") && String.eq(eq, "="))
    case lhs <> eq <> a <> op <> b <> keyword <> subject <> cmp <> value <> Nil{}:
      Instruction.read_conditional(a, op, b, cmp, value, String.eq(lhs, "acc") && String.eq(eq, "=") && String.eq(keyword, "if") && String.eq(subject, "acc"))
    case _:
      None{}

def Instruction.read(line: String) -> Maybe<&2, Instruction>:
  Instruction.read_words(String.split(line, ' '))

def parse_lines.instruction(acc: List<&2, Instruction>, instruction: Maybe<&2, Instruction>) -> List<&2, Instruction>:
  match instruction:
    case None{}:
      acc
    case Some{instruction}:
      instruction <> acc

def parse_lines(lines: List<&2, String>, acc: List<&2, Instruction>) -> List<&2, Instruction>:
  match lines:
    case Nil{}:
      acc
    case h <> t:
      parse_lines(t, parse_lines.instruction(acc, Instruction.read(h)))

def execute_instructions(instructions: List<&2,  Instruction>, acc: NNat) -> NNat:
  match instructions:
    case Nil{}:
      acc
    case h <> t:
      execute_instructions(t, Instruction.execute(acc, h))

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("./input.txt")

    instructions: List<&2, Instruction> = List.reverse(&2, Instruction, parse_lines(lines, []))

    start: NNat = NNat{2026n, Positive{}}
    result: NNat = execute_instructions(instructions, start)

    IO.print("Part 1: " ++ NNat.show(result))
