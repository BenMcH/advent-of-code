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

def parse_lines(lines: List<&2, String>) -> List<&2, Instruction>:
  match lines:
    case Nil{}:
      []
    case h <> t:
      parse_lines.instruction(parse_lines(t), Instruction.read(h))

def execute_instructions(instructions: List<&2,  Instruction>, acc: Signed.Int) -> Signed.Int:
  match instructions:
    case Nil{}:
      acc
    case h <> t:
      execute_instructions(t, Instruction.execute(acc, h))

type Interval is Data:
  Interval{lo: Signed.Int, hi: Signed.Int}

def int_min_choose(a: Signed.Int, b: Signed.Int, order: Cmp) -> Signed.Int:
  match order:
    case GT{}: b
    case _: a

def int_min(+a: Signed.Int, +b: Signed.Int) -> Signed.Int:
  int_min_choose(a, b, Signed.Int.cmp(a, b))

def int_max_choose(a: Signed.Int, b: Signed.Int, order: Cmp) -> Signed.Int:
  match order:
    case LT{}: b
    case _: a

def int_max(+a: Signed.Int, +b: Signed.Int) -> Signed.Int:
  int_max_choose(a, b, Signed.Int.cmp(a, b))

def int_step(x: Signed.Int, sign: Signed.Sign) -> Signed.Int:
  Signed.Int.add(x, Signed.Int{1n, sign})

def interval_put(lo: Signed.Int, hi: Signed.Int, tail: List<&2, Interval>, order: Cmp) -> List<&2, Interval>:
  match order:
    case GT{}: tail
    case _: Interval{lo, hi} <> tail

def interval_add(+lo: Signed.Int, +hi: Signed.Int, tail: List<&2, Interval>) -> List<&2, Interval>:
  interval_put(lo, hi, tail, Signed.Int.cmp(lo, hi))

def interval_reverse(interval: Interval, op: Operation) -> Interval:
  match interval op:
    case Interval{lo, hi} Add{+val}:
      Interval{Signed.Int.add(lo, Signed.Int.negate(val)), Signed.Int.add(hi, Signed.Int.negate(val))}
    case Interval{lo, hi} Reflect{+val}:
      Interval{Signed.Int.add(val, Signed.Int.negate(hi)), Signed.Int.add(val, Signed.Int.negate(lo))}

def interval_branches(original: Interval, reversed: Interval, condition: Condition, tail: List<&2, Interval>) -> List<&2, Interval>:
  match original reversed condition:
    case _ Interval{lo, hi} Always{}:
      interval_add(lo, hi, tail)
    case Interval{lo, hi} Interval{a, b} LessThan{+val}:
      interval_add(a, int_min(b, int_step(val, Signed.Negative{})), interval_add(int_max(lo, val), hi, tail))
    case Interval{lo, hi} Interval{a, b} GreaterThan{+val}:
      interval_add(int_max(a, int_step(val, Signed.Positive{})), b, interval_add(lo, int_min(hi, val), tail))

def interval_apply_one(+interval: Interval, instruction: Instruction, tail: List<&2, Interval>) -> List<&2, Interval>:
  match instruction:
    case Instruction{condition, operation}:
      interval_branches(interval, interval_reverse(interval, operation), condition, tail)

def interval_apply(xs: List<&2, Interval>, +instruction: Instruction, acc: List<&2, Interval>) -> List<&2, Interval>:
  match xs:
    case Nil{}: acc
    case h <> t:
      interval_apply(t, instruction, interval_apply_one(h, instruction, acc))

def interval_le(a: Interval, b: Interval) -> Bool:
  match a b:
    case Interval{lo, _} Interval{other, _}:
      Bool.not(Cmp.is_gt(Signed.Int.cmp(lo, other)))

def interval_merge_choose(a: Signed.Int, b: Signed.Int, lo: Signed.Int, hi: Signed.Int, acc: List<&2, Interval>, separate: Bool) -> Interval & List<&2, Interval>:
  match separate:
    case True{}: (Interval{lo, hi}, Interval{a, b} <> acc)
    case False{}: (Interval{a, int_max(b, hi)}, acc)

def interval_merge_compare(current: Interval, acc: List<&2, Interval>, +lo: Signed.Int, hi: Signed.Int) -> Interval & List<&2, Interval>:
  match current:
    case Interval{a, +b}:
      interval_merge_choose(a, b, lo, hi, acc, Cmp.is_gt(Signed.Int.cmp(lo, int_step(b, Signed.Positive{}))))

def interval_merge(xs: List<&2, Interval>, state: Interval & List<&2, Interval>) -> List<&2, Interval>:
  match xs state:
    case Nil{} Tuple{current, acc}: current <> acc
    case Interval{lo, hi} <> t Tuple{current, acc}:
      interval_merge(t, interval_merge_compare(current, acc, lo, hi))

def interval_normalize_sorted(xs: List<&2, Interval>) -> List<&2, Interval>:
  match xs:
    case Nil{}: []
    case h <> t: interval_merge(t, (h, []))

def interval_normalize(xs: List<&2, Interval>) -> List<&2, Interval>:
  interval_normalize_sorted(List.sort(~Interval, ~interval_le, xs))

def interval_size(size: Signed.Int) -> Nat:
  match size:
    case Signed.Int{n, _}: 1n+n

def interval_count(xs: List<&2, Interval>, total: Nat) -> Nat:
  match xs:
    case Nil{}: total
    case Interval{lo, hi} <> t:
      interval_count(t, (total + interval_size(Signed.Int.add(hi, Signed.Int.negate(lo))) : Nat))

# Disjoint outputs have disjoint preimages, so batches can be counted separately.
type Task is Data:
  Task{instructions: List<&2, Instruction>, intervals: List<&2, Interval>}

def batch_split(xs: List<&2, Interval>, n: Nat, acc: List<&2, Interval>) -> List<&2, Interval> & List<&2, Interval>:
  match xs n:
    case Nil{} _: (acc, [])
    case h <> t 0n: (acc, h <> t)
    case h <> t 1n+p: batch_split(t, p, h <> acc)

def batch_queue(parts: List<&2, Interval> & List<&2, Interval>, +instructions: List<&2, Instruction>, tasks: List<&2, Task>) -> List<&2, Task>:
  match parts:
    case Tuple{a, b}: Task{instructions, a} <> Task{instructions, b} <> tasks

def batch_step(+instructions: List<&2, Instruction>, +intervals: List<&2, Interval>, tasks: List<&2, Task>, large: Bool) -> List<&2, Task>:
  match large:
    case True{}: batch_queue(batch_split(intervals, 256n, []), instructions, tasks)
    case False{}: Task{instructions, intervals} <> tasks

def batch_after_step(instructions: List<&2, Instruction>, +intervals: List<&2, Interval>, tasks: List<&2, Task>) -> List<&2, Task>:
  batch_step(instructions, intervals, tasks, Nat.is_gt(List.length(&2, Interval, intervals), 256n))

# Fuel bounds the work queue; exhaustion is reported instead of returning a partial count.
def batch_count(fuel: Nat, tasks: List<&2, Task>, total: Nat) -> Maybe<&2, Nat>:
  match fuel tasks:
    case 0n _: None{}
    case 1n+f Nil{}: Some{total}
    case 1n+f Task{Nil{}, intervals} <> rest:
      batch_count(f, rest, interval_count(intervals, total))
    case 1n+f Task{h <> t, intervals} <> rest:
      batch_count(f, batch_after_step(t, interval_normalize(interval_apply(intervals, h, [])), rest), total)

def show_answer(answer: Maybe<&2, Nat>) -> String:
  match answer:
    case Some{x}: Nat.show(x)
    case None{}: "out of fuel"

def main() -> IO(Unit):
  do IO<Unit>:
    lines : List<&2, String> <- Resources.read_lines("./input.txt")

    +instructions: List<&2, Instruction> = parse_lines(lines)

    start: Signed.Int = Signed.Int{2026n, Signed.Positive{}}
    result: Signed.Int = execute_instructions(instructions, start)

    IO.print("Part 1: " ++ Signed.Int.show(result))
    +target: Signed.Int = Signed.Int{2026n, Signed.Positive{}}
    answer: Maybe<&2, Nat> = batch_count(10000000n, [Task{List.reverse(&2, Instruction, instructions), [Interval{target, target}]}], 0n)
    IO.print("Part 2: " ++ show_answer(answer))
