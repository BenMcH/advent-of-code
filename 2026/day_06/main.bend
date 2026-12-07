# Advent of Code 2026, Day 6
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

type Edge is Data:
  Edge{from: String, to: String}

def parse_label(s: String) -> Maybe<&2, String>:
  match s:
    case SNil{}:
      None{}
    case _:
      Some{s}

def parse_neighbors(xs: List<&2, String>, +from: String) -> Maybe<&2, List<&2, Edge>>:
  match xs:
    case Nil{}:
      Some{[]}
    case Con{h, t}:
      do Maybe<&2, List<&2, Edge>>:
        to: String <- parse_label(String.trim(h))
        edges: List<&2, Edge> <- parse_neighbors(t, from)
        return Edge{from, to} <> edges

def parse_edge_line(s: String, parts: List<&2, String>) -> Maybe<&2, List<&2, Edge>>:
  match s parts:
    case SNil{} _:
      Some{[]}
    case _ Con{from, Con{targets, Nil{}}}:
      do Maybe<&2, List<&2, Edge>>:
        label: String <- parse_label(String.trim(from))
        parse_neighbors(String.split(targets, ','), label)
    case _ _:
      None{}

def parse_lines(lines: List<&2, String>) -> Maybe<&2, List<&2, Edge>>:
  match lines:
    case Nil{}:
      Some{[]}
    case Con{h, t}:
      +line = String.trim(h)
      do Maybe<&2, List<&2, Edge>>:
        edges: List<&2, Edge> <- parse_edge_line(line, String.split(line, '-'))
        rest: List<&2, Edge> <- parse_lines(t)
        return List.append(&2, Edge, edges, rest)

def edge_list(parsed: Maybe<&2, List<&2, Edge>>) -> List<&2, Edge>:
  match parsed:
    case None{}:
      Nil{}
    case Some{x}:
      x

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
      with_from = increment_degree(degrees, from)
      count_degrees(tail, increment_degree(with_from, to))

def show_degree(entry: +Sigma<String, _ => Nat>) -> String:
  (node, degree) = entry
  node ++ ": " ++ Nat.show(degree)

def keep_edge(keep: Bool, edge: Edge, tail: List<&2, Edge>) -> List<&2, Edge>:
  match keep:
    case True{}:
      edge <> tail
    case False{}:
      tail

def remaining_edges(edges: List<&2, Edge>, +survivors: Map<&2, Nat>) -> List<&2, Edge>:
  match edges:
    case Nil{}:
      Nil{}
    case Edge{+from, +to} <> tail:
      keep = Pair.snd(Map<&2, Nat>, Bool, Map.has(&2, Nat, survivors, from))
          && Pair.snd(Map<&2, Nat>, Bool, Map.has(&2, Nat, survivors, to))
      keep_edge(keep, Edge{from, to}, remaining_edges(tail, survivors))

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
  +seeded = seed_survivors(Map.to_list(&2, Nat, degrees), Map.new(&2, Nat))
  +surviving_edges = remaining_edges(edges, seeded)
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
