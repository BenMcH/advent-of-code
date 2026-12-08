# Advent of Code 2026, Day 7
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Sign is Data:
  Positive{}
  Negative{}

type NNat is Data:
  NNat{n: Nat, positive: Sign}

def maybe_nat(n: Maybe<&2, Nat>) -> Nat:
  match n:
    case None{}:
      999999n
    case Some{x}:
      x

def NNat.read(s: String) -> NNat:
  match s:
    case SCon{'-', x}:
      NNat{maybe_nat(Nat.read(x)), Negative{}}
    case SCon{'+', x}:
      NNat{maybe_nat(Nat.read(x)), Positive{}}
    case x:
      NNat{maybe_nat(Nat.read(x)), Positive{}}

def NNat.show(n: NNat) -> String:
  match n:
  case NNat{x, Positive{}}:
    Nat.show(x)
  case NNat{x, Negative{}}:
    "-"++Nat.show(x)

type Coordinate is Data:
  Coordinate{x: NNat, y: NNat}

def Coordinate.show(c: Maybe<&2, Coordinate>) -> String:
  match c:
    case Some{Coordinate{x, y}}:
      NNat.show(x)++","++NNat.show(y)
    case None{}:
      "NO COORDINATES"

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

def Coordinate.add(a: Coordinate, b: Coordinate) -> Coordinate:
  match a b:
    case Coordinate{ax, ay} Coordinate{bx, by}:
      Coordinate{NNat.add(ax, bx), NNat.add(ay, by)}

def NNat.half(value: NNat) -> NNat:
  match value:
    case NNat{n, sign}:
      NNat{Nat.div(n, 2n), sign}

def NNat.midpoint(a: NNat, b: NNat) -> NNat:
  NNat.half(NNat.add(a, b))

def midpoint(a: Coordinate, b: Coordinate) -> Coordinate:
  match a b:
    case Coordinate{ax, ay} Coordinate{bx, by}:
      Coordinate{NNat.midpoint(ax, bx), NNat.midpoint(ay, by)}

def CoordinateMap() -> Data:
  Map<&2, Maybe<&2, Coordinate>>

def lookup(map: CoordinateMap, key: String) -> CoordinateMap & Maybe<&2, Coordinate>:
  Map.get(Maybe<&2, Coordinate>, None{}, map, key)

def try_parse_coord(con: List<&2, String>) -> Maybe<&2, Coordinate>:
  match con:
  case +h <> t <> Nil{}:
    Some{Coordinate{NNat.read(h), NNat.read(t)}}
  case _:
    None{}

def between_after_b(h: String, a_coord: Coordinate, result: CoordinateMap & Maybe<&2, Coordinate>) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match result:
    case Tuple{map, None{}}:
      (map, (h, None{}))
    case Tuple{map, Some{b_coord}}:
      (map, (h, Some{midpoint(a_coord, b_coord)}))

def between_after_a(h: String, b: String, result: CoordinateMap & Maybe<&2, Coordinate>) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match result:
    case Tuple{map, None{}}:
      (map, (h, None{}))
    case Tuple{map, Some{a_coord}}:
      between_after_b(h, a_coord, lookup(map, b))

def at_after_coord(h: String, map: CoordinateMap, coord: Maybe<&2, Coordinate>) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match coord:
    case None{}:
      (map, (SNil{}, None{}))
    case Some{value}:
      (map, (h, Some{value}))

def parse_at(h: String, coord: String, map: CoordinateMap, is_keyword: Bool, at_keyword: Bool) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match is_keyword at_keyword:
    case True{} True{}:
      at_after_coord(h, map, try_parse_coord(String.split(coord, ',')))
    case _ _:
      (map, (SNil{}, None{}))

def parse_between(h: String, a: String, b: String, map: CoordinateMap, is_keyword: Bool, between_keyword: Bool, and_keyword: Bool) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match is_keyword between_keyword and_keyword:
    case True{} True{} True{}:
      between_after_a(h, b, lookup(map, a))
    case _ _ _:
      (map, (SNil{}, None{}))

def from_after_lookup(h: String, offset: Coordinate, result: CoordinateMap & Maybe<&2, Coordinate>) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match result:
    case Tuple{map, None{}}:
      (map, (h, None{}))
    case Tuple{map, Some{target}}:
      (map, (h, Some{Coordinate.add(target, offset)}))

def from_after_offset(h: String, target: String, map: CoordinateMap, offset: Maybe<&2, Coordinate>) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match offset:
    case None{}:
      (map, (h, None{}))
    case Some{distance}:
      from_after_lookup(h, distance, lookup(map, target))

def parse_from(h: String, offset: String, target: String, map: CoordinateMap, is_keyword: Bool, from_keyword: Bool) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match is_keyword from_keyword:
    case True{} True{}:
      from_after_offset(h, target, map, try_parse_coord(String.split(offset, ',')))
    case _ _:
      (map, (SNil{}, None{}))

# Use String.eq to avoid expanding nested string patterns during checking.
# https://github.com/bendlang/bend/issues/1266
def try_parse_parts(cons: List<&2, String>, map: CoordinateMap) -> CoordinateMap & (String & Maybe<&2, Coordinate>):
  match cons:
    case h <> verb <> keyword <> coord <> Nil{}:
      parse_at(h, coord, map, String.eq(verb, "is"), String.eq(keyword, "at"))
    case h <> verb <> keyword <> a <> conjunction <> b <> Nil{}:
      parse_between(h, a, b, map, String.eq(verb, "is"), String.eq(keyword, "between"), String.eq(conjunction, "and"))
    case h <> verb <> offset <> keyword <> target <> Nil{}:
      parse_from(h, offset, target, map, String.eq(verb, "is"), String.eq(keyword, "from"))
    case _:
      (map, (SNil{}, None{}))

def finish_parse(line: String, result: CoordinateMap & (String & Maybe<&2, Coordinate>)) -> CoordinateMap & Maybe<&2, String>:
  match result:
    case Tuple{map, Tuple{name, Some{coord}}}:
      (Map.set(&2, Maybe<&2, Coordinate>, map, name, Some{coord}), None{})
    case Tuple{map, Tuple{SNil{}, None{}}}:
      (map, None{})
    case Tuple{map, Tuple{name, None{}}}:
      (map, Some{line})

def try_parse(+line: String, map: CoordinateMap) -> CoordinateMap & Maybe<&2, String>:
  finish_parse(line, try_parse_parts(String.split(line, ' '), map))

def requeue(tail: List<&2, String>, result: CoordinateMap & Maybe<&2, String>) -> List<&2, String> & CoordinateMap:
  match result:
    case Tuple{map, None{}}:
      (tail, map)
    case Tuple{map, Some{line}}:
      (List.append(&2, String, tail, line <> Nil{}), map)

def parse_lines(fuel: Nat, state: List<&2, String> & CoordinateMap) -> CoordinateMap:
  match fuel state:
    case 0n Tuple{pending, map}:
      map
    case 1n+rest Tuple{Nil{}, map}:
      map
    case 1n+rest Tuple{Con{line, tail}, map}:
      parse_lines(rest, requeue(tail, try_parse(line, map)))


def smt_integer(value: NNat) -> String:
  match value:
    case NNat{n, Positive{}}:
      Nat.show(n)
    case NNat{n, Negative{}}:
      "(- "++Nat.show(n)++")"

def smt_point(axis: String, name: String) -> String:
  "("++axis++" \""++name++"\")"

def smt_assert(left: String, right: String) -> String:
  "(assert (= "++left++" "++right++"))\n"

def smt_anchor(+name: String, point: Maybe<&2, Coordinate>, is_word: Bool, at_word: Bool) -> String:
  match point is_word at_word:
    case Some{Coordinate{x, y}} True{} True{}:
      smt_assert(smt_point("x", name), smt_integer(x))++
      smt_assert(smt_point("y", name), smt_integer(y))
    case _ _ _:
      ""

def smt_offset_axis(+axis: String, name: String, target: String, offset: NNat) -> String:
  smt_assert(smt_point(axis, name), "(+ "++smt_point(axis, target)++" "++smt_integer(offset)++")")

def smt_offset(+name: String, +target: String, offset: Maybe<&2, Coordinate>, is_word: Bool, from_word: Bool) -> String:
  match offset is_word from_word:
    case Some{Coordinate{x, y}} True{} True{}:
      smt_offset_axis("x", name, target, x)++smt_offset_axis("y", name, target, y)
    case _ _ _:
      ""

def smt_midpoint_axis(+axis: String, name: String, a: String, b: String) -> String:
  smt_assert("(* 2 "++smt_point(axis, name)++")", "(+ "++smt_point(axis, a)++" "++smt_point(axis, b)++")")

def smt_midpoint(+name: String, +a: String, +b: String, is_word: Bool, between_word: Bool, and_word: Bool) -> String:
  match is_word between_word and_word:
    case True{} True{} True{}:
      smt_midpoint_axis("x", name, a, b)++smt_midpoint_axis("y", name, a, b)
    case _ _ _:
      ""

def smt_instruction(parts: List<&2, String>) -> String:
  match parts:
    case name <> verb <> keyword <> coord <> Nil{}:
      smt_anchor(name, try_parse_coord(String.split(coord, ',')), String.eq(verb, "is"), String.eq(keyword, "at"))
    case name <> verb <> coord <> keyword <> target <> Nil{}:
      smt_offset(name, target, try_parse_coord(String.split(coord, ',')), String.eq(verb, "is"), String.eq(keyword, "from"))
    case name <> verb <> keyword <> a <> conjunction <> b <> Nil{}:
      smt_midpoint(name, a, b, String.eq(verb, "is"), String.eq(keyword, "between"), String.eq(conjunction, "and"))
    case _:
      ""

def smt_instructions(lines: List<&2, String>) -> String:
  match lines:
    case Nil{}:
      ""
    case Con{line, tail}:
      smt_instruction(String.split(line, ' '))++smt_instructions(tail)

def finish_part_2_write(written: File & Result<&1, &1, U32 & String, Unit>) -> IO(Unit):
  (file, result) = written
  do IO<Unit>:
    File.close(file)
    IO.pass(Unit)(result)

def write_part_2(lines: List<&2, String>) -> IO(Unit):
  text = "(declare-fun x (String) Real)\n(declare-fun y (String) Real)\n"++
    smt_instructions(lines)++
    "(check-sat)\n(get-value ((x \"X\") (y \"X\")))\n"
  do IO<Unit>:
    file : File <- IO.try(File, File.open("part_2.z3", "w"))
    written : File & Result<&1, &1, U32 & String, Unit> <- File.write(file, text)
    finish_part_2_write(written)

def main() -> IO(Unit):
  do IO<Unit>:
    +lines : List<&2, String> <- Resources.read_lines("./input.txt")
    map: CoordinateMap = parse_lines(10000n, (lines, Map.new(&2, Maybe<&2, Coordinate>)))

    IO.print("Part 1: "++Coordinate.show(Pair.snd(CoordinateMap, Maybe<&2, Coordinate>,lookup(map, "SHOVEL"))))
    write_part_2(lines)
    IO.print("Part 2 written to part_2.z3")
