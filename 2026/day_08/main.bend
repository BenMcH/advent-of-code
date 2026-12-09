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


def main() -> IO(Unit):
  do IO<Unit>:
    lines: List<&2, String> <- Resources.read_lines("./input.txt")
    lines: String & (String & String) = get_lines(lines)

    input: Maybe<&2, Input> = parse_input(lines)

    IO.print(part_one(input))
