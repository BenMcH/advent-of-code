# Advent of Code 2026, Day 8
# Run with: bend main.bend
import Base
import  ../resources.bend as Resources

type Input is Data:
  Input{seed: String, start: Nat, length: Nat}

def Input.show(input: Maybe<&2, Input>) -> String:
  match input:
    case Some{Input{seed, start, length}}:
      "Input{"++seed++","++Nat.show(start)++","++Nat.show(length)++"}"
    case None{}:
      "Invalid Input"

def get_lines(lines: List<&2, String>) -> String & (String & String):
  match lines:
    case Con{seed, Con{start, Con{length, Nil{}}}}:
      (seed, (start, length))
    case _:
      ("", ("", ""))

def input(seed: String, start: Maybe<&2, Nat>, length: Maybe<&2, Nat>) -> Maybe<&2, Input>:
  match start length:
    case Some{start} Some{length}:
      Some{Input{seed, start, length}}
    case _ _:
      None{}

def parse_input(state: String & (String & String)) -> Maybe<&2, Input>:
  (seed, (start, length)) = state

  seed = String.drop(seed, 6n)
  start = Nat.read(String.drop(start, 16n))
  length = Nat.read(String.drop(length, 17n))

  input(seed, start, length)

def step(fuel: Nat, +str: String, +index: Nat, +required: Nat, has_met: Bool) -> String:
  match fuel has_met:
    case 0n _:
      str
    case 1n+remaining True{}:
      str
    case 1n+remaining False{}:
      part = String.take(String.drop(str, Nat.sub(index, 1n)), index)
      +str = str ++ String.reverse(part)

      len = String.length(str)
      step(remaining, str, Nat.add(index, 1n), required, Nat.is_ge(len, required))

def part_one(input: Maybe<&2, Input>) -> String:
  match input:
    case Some{Input{seed, +start, +len}}:
      line: String = step(99999n, seed, 1n, Nat.add(start, len), False{})
      String.take(String.drop(line, Nat.sub(start, 1n)), len)
    case None{}:
      ""

def triangular_half(n: Nat) -> Nat:
  Nat.div(Nat.add(n, 1n), 2n)

def triangular_odd(+n: Nat) -> Nat:
  Nat.add(n, Nat.sub(1n, Nat.mod(n, 2n)))

# Find the largest k with k*(k+1)/2 <= offset, one bit at a time.
def find_block(fuel: Nat, +bit: Nat, +k: Nat, +offset: Nat) -> Nat:
  match fuel:
    case 0n:
      k
    case 1n+remaining:
      +candidate = Nat.add(k, bit)
      fits = Nat.is_le(triangular_half(candidate), Nat.div(offset, triangular_odd(candidate)))
      find_block(remaining, Nat.div(bit, 2n), Nat.add(k, Nat.mul(bit, U32.to_nat(Bool.to_u32(fits)))), offset)

def origin(fuel: Nat, position: Nat, +seed_length: Nat, in_seed: Bool) -> Nat:
  match fuel in_seed:
    case 0n _:
      position
    case 1n+remaining True{}:
      position
    case 1n+remaining False{}:
      +offset = Nat.sub(position, seed_length)
      # A 25-bit block number covers the 48-bit range accepted by Nat.read.
      +k = find_block(25n, 16777216n, 0n, offset)
      block_start = Nat.mul(triangular_half(k), triangular_odd(k))
      # Block k copies positions k through 2*k in reverse order.
      +source = Nat.sub(Nat.add(k, k), Nat.sub(offset, block_start))
      origin(remaining, source, seed_length, Nat.is_lt(source, seed_length))

def password_slice(length: Nat, +seed: String, +seed_length: Nat, +position: Nat) -> String:
  match length:
    case 0n:
      ""
    case 1n+remaining:
      # For seeds of length >= 2, each jump at least halves positions >= 24.
      index = origin(72n, position, seed_length, Nat.is_lt(position, seed_length))
      String.take(String.drop(seed, index), 1n) ++
        password_slice(remaining, seed, seed_length, Nat.add(position, 1n))

def repeat_char(length: Nat, +ch: Char) -> String:
  match length:
    case 0n:
      ""
    case 1n+remaining:
      SCon{ch, repeat_char(remaining, ch)}

def part_two_slice(+seed: String, start: Nat, length: Nat) -> String:
  match seed:
    case SNil{}:
      ""
    case SCon{ch, SNil{}}:
      repeat_char(length, ch)
    case _:
      password_slice(length, seed, String.length(seed), start)

def part_two(input: Maybe<&2, Input>) -> String:
  match input:
    case Some{Input{seed, start, length}}:
      offset = Nat.mul(10000000n, 10000000n)
      part_two_slice(seed, Nat.sub(Nat.add(start, offset), 1n), length)
    case None{}:
      ""

def main() -> IO(Unit):
  do IO<Unit>:
    lines: List<&2, String> <- Resources.read_lines("./input.txt")
    lines: String & (String & String) = get_lines(lines)

    +input: Maybe<&2, Input> = parse_input(lines)

    IO.print(part_one(input))
    IO.print(part_two(input))
