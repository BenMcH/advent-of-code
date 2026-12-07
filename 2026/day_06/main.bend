# Advent of Code 2026, Day 6
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Edge is Data:
  Edge{from: Nat, to: Nat}

def append_digit(valid: Bool, c: Char, acc: Nat) -> Maybe<&2, Nat>:
  match valid:
    case True{}:
      value = U32.to_nat((Char.to_u32(c) - 48 : U32))
      Some{(acc * 10n + value : Nat)}
    case False{}:
      None{}

def parse_digits(s: String, acc: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match s acc:
    case SNil{} _:
      acc
    case SCon{+c, rest} Some{n}:
      parse_digits(rest, append_digit(Char.is_digit(c), c, n))
    case SCon{_, _} None{}:
      None{}

def parse_label(s: String) -> Maybe<&2, Nat>:
  match s:
    case SNil{}:
      None{}
    case _:
      parse_digits(s, Some{0n})

def prepend_edges(xs: Maybe<&2, List<&2, Edge>>, ys: Maybe<&2, List<&2, Edge>>) -> Maybe<&2, List<&2, Edge>>:
  match xs ys:
    case Some{left} Some{right}:
      Some{List.append(&2, Edge, left, right)}
    case _ _:
      None{}

def prepend_edge(to: Maybe<&2, Nat>, rest: Maybe<&2, List<&2, Edge>>, from: Nat) -> Maybe<&2, List<&2, Edge>>:
  match to rest:
    case Some{label} Some{edges}:
      Some{Edge{from, label} <> edges}
    case _ _:
      None{}

def parse_neighbors(xs: List<&2, String>, +from: Nat) -> Maybe<&2, List<&2, Edge>>:
  match xs:
    case Nil{}:
      Some{[]}
    case Con{h, t}:
      prepend_edge(parse_label(String.trim(h)), parse_neighbors(t, from), from)

def parse_neighbors_from(from: Maybe<&2, Nat>, targets: String) -> Maybe<&2, List<&2, Edge>>:
  match from:
    case Some{label}:
      parse_neighbors(String.split(targets, ','), label)
    case None{}:
      None{}

def parse_edge_line(s: String, parts: List<&2, String>) -> Maybe<&2, List<&2, Edge>>:
  match s parts:
    case SNil{} _:
      Some{[]}
    case _ Con{from, Con{targets, Nil{}}}:
      parse_neighbors_from(parse_label(String.trim(from)), targets)
    case _ _:
      None{}

def parse_lines(lines: List<&2, String>) -> Maybe<&2, List<&2, Edge>>:
  match lines:
    case Nil{}:
      Some{[]}
    case Con{h, t}:
      +line = String.trim(h)
      prepend_edges(parse_edge_line(line, String.split(line, '-')), parse_lines(t))

def edge_list(parsed: Maybe<&2, List<&2, Edge>>) -> List<&2, Edge>:
  match parsed:
    case None{}:
      Nil{}
    case Some{x}:
      x

# Base.Map uses string keys, so encode each numeric label with Nat.show.
def set_incremented_degree(entry: Map<&2, Nat> & Nat, key: String) -> Map<&2, Nat>:
  (degrees, degree) = entry
  Map.set(&2, Nat, degrees, key, (degree + 1n : Nat))

def increment_degree(degrees: Map<&2, Nat>, +key: String) -> Map<&2, Nat>:
  set_incremented_degree(Map.get(Nat, 0n, degrees, key), key)

def count_degrees(edges: List<&2, Edge>, degrees: Map<&2, Nat>) -> Map<&2, Nat>:
  match edges:
    case Nil{}:
      degrees
    case Con{Edge{from, to}, tail}:
      with_from = increment_degree(degrees, Nat.show(from))
      count_degrees(tail, increment_degree(with_from, Nat.show(to)))

def show_degree(entry: +Sigma<String, _ => Nat>) -> String:
  (node, degree) = entry
  node ++ ": " ++ Nat.show(degree)

def degree_list(node: String, tail: List<&2, String>, low_degree: Bool) -> List<&2, String>:
  match low_degree:
    case True{}:
      node <> tail
    case False{}:
      tail

def recombine_nodes(entry: +Sigma<String, _ => Nat>, tail: List<&2, String>) -> List<&2, String>:
  (node, degree) = entry
  degree_list(node, tail, Nat.is_le(degree, 3n))

def nodes_to_remove(degrees: List<&2, +Sigma<String, _ => Nat>>) -> List<&2, String>:
  match degrees:
    case Nil{}:
      Nil{}
    case head <> tail:
      recombine_nodes(head, nodes_to_remove(tail))

def keep_edge(drop: Bool, edge: Edge, tail: List<&2, Edge>) -> List<&2, Edge>:
  match drop:
    case True{}:
      tail
    case False{}:
      edge <> tail

def remaining_edges(edges: List<&2, Edge>, +removed: List<&2, String>) -> List<&2, Edge>:
  match edges:
    case Nil{}:
      Nil{}
    case Edge{+from, +to} <> tail:
      drop = List.contains(~String, ~String.eq, removed, Nat.show(from))
          || List.contains(~String, ~String.eq, removed, Nat.show(to))
      keep_edge(drop, Edge{from, to}, remaining_edges(tail, removed))

def seed_survivor(drop: Bool, node: String, degrees: Map<&2, Nat>) -> Map<&2, Nat>:
  match drop:
    case True{}:
      degrees
    case False{}:
      Map.set(&2, Nat, degrees, node, 0n)

def seed_survivors(entries: List<&2, +Sigma<String, _ => Nat>>, degrees: Map<&2, Nat>) -> Map<&2, Nat>:
  match entries:
    case Nil{}:
      degrees
    case head <> tail:
      (+node, degree) = head
      seeded = seed_survivor(Nat.is_le(degree, 3n), node, degrees)
      seed_survivors(tail, seeded)

def unwrap_layer(edges: List<&2, Edge>, degrees: Map<&2, Nat>) -> +Sigma<List<&2, Edge>, _ => Map<&2, Nat>>:
  +entries = Map.to_list(&2, Nat, degrees)
  +surviving_edges = remaining_edges(edges, nodes_to_remove(entries))
  seeded = seed_survivors(entries, Map.new(&2, Nat))
  (surviving_edges, count_degrees(surviving_edges, seeded))

def layer_size(layer: +Sigma<List<&2, Edge>, _ => Map<&2, Nat>>) -> Nat:
  (_, degrees) = layer
  Map.size(&2, Nat, degrees)

def cull_layers(
  fuel: Nat,
  done: Bool,
  layer: +Sigma<List<&2, Edge>, _ => Map<&2, Nat>>
) -> +Sigma<List<&2, Edge>, _ => Map<&2, Nat>>:
  match fuel done:
    case 0n _:
      layer
    case 1n+rest True{}:
      layer
    case 1n+rest False{}:
      (edges, degrees) = layer
      +next = unwrap_layer(edges, degrees)
      cull_layers(rest, Nat.is_le(layer_size(next), 1n), next)

def show_layer(layer: +Sigma<List<&2, Edge>, _ => Map<&2, Nat>>) -> String:
  (_, degrees) = layer
  List.show(~&2, ~+Sigma<String, _ => Nat>, ~show_degree, Map.to_list(&2, Nat, degrees))

def main() -> IO(Unit):
  do IO<Unit>:
    lines: List<&2, String> <- Resources.read_lines("./input.txt")

    m_list: Maybe<&2, List<&2, Edge>> = parse_lines(lines)
    +edges: List<&2, Edge> = edge_list(m_list)
    degrees: Map<&2, Nat> = count_degrees(edges, Map.new(&2, Nat))
    +initial: +Sigma<List<&2, Edge>, _ => Map<&2, Nat>> = (edges, degrees)
    +size: Nat = layer_size(initial)
    IO.print(show_layer(cull_layers(size, Nat.is_le(size, 1n), initial)))
