# Advent of Code 2026, Day 10
# Run with: bend main.bend
import Base
import ../Int.bend as Signed
import ../resources.bend as Resources

type Operation is Data:
  Add{val: Signed.Int}       # acc + val
  Reflect{val: Signed.Int}   # val - acc

type Condition is Data:
  Always{}
  LessThan{val: Signed.Int}
  GreaterThan{val: Signed.Int}

type Instruction is Data:
  Instruction{condition: Condition, operation: Operation}


def Operation.execute(acc: Signed.Int, operation: Operation) -> Signed.Int:
  match operation:
    case Add{val}:
      Signed.Int.add(acc, val)
    case Reflect{val}:
      Signed.Int.add(val, Signed.Int.negate(acc))

def Condition.matches(acc: Signed.Int, condition: Condition) -> Bool:
  match condition:
    case Always{}:
      True{}
    case LessThan{val}:
      Cmp.is_lt(Signed.Int.cmp(acc, val))
    case GreaterThan{val}:
      Cmp.is_gt(Signed.Int.cmp(acc, val))

def Instruction.execute_if(acc: Signed.Int, operation: Operation, applies: Bool) -> Signed.Int:
  match applies:
    case False{}:
      acc
    case True{}:
      Operation.execute(acc, operation)

def Instruction.execute(+acc: Signed.Int, instruction: Instruction) -> Signed.Int:
  match instruction:
    case Instruction{condition, operation}:
      Instruction.execute_if(acc, operation, Condition.matches(acc, condition))

def Operation.from_number(n: Maybe<&2, Signed.Int>, add: Bool) -> Maybe<&2, Operation>:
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
      Operation.from_number(Signed.Int.read(b), True{})
    case False{} True{}:
      Operation.from_number(Signed.Int.read(a), False{})
    case False{} False{}:
      None{}

def Operation.read(+a: String, +op: String, +b: String) -> Maybe<&2, Operation>:
  Operation.read_choice(a, b, String.eq(a, "acc") && String.eq(op, "+"), String.eq(b, "acc") && String.eq(op, "-"))

def Condition.from_signed(n: Maybe<&2, Signed.Int>, less: Bool) -> Maybe<&2, Condition>:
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
      Condition.from_signed(Signed.Int.read(value), True{})
    case False{} True{}:
      Condition.from_signed(Signed.Int.read(value), False{})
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

def execute_instructions(instructions: List<&2,  Instruction>, acc: Signed.Int) -> Signed.Int:
  match instructions:
    case Nil{}:
      acc
    case h <> t:
      execute_instructions(t, Instruction.execute(acc, h))

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("./input.txt")

    instructions: List<&2, Instruction> = List.reverse(&2, Instruction, parse_lines(lines, []))

    start: Signed.Int = Signed.Int{2026n, Signed.Positive{}}
    result: Signed.Int = execute_instructions(instructions, start)

    IO.print("Part 1: " ++ Signed.Int.show(result))
