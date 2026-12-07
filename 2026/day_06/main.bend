# Advent of Code 2026, Day 6
# Run with: bend main.bend
import Base
import ../resources.bend as Resources

def Adjacency() -> Data:
  Map<&2, List<&2, String>>

def prepend_neighbor(entry: Adjacency & List<&2, String>, node: String, neighbor: String) -> Adjacency:
  (graph, neighbors) = entry
  Map.set(&2, List<&2, String>, graph, node, neighbor <> neighbors)

def add_neighbor(graph: Adjacency, +node: String, neighbor: String) -> Adjacency:
  prepend_neighbor(Map.get(List<&2, String>, [], graph, node), node, neighbor)

def parse_label(s: String) -> Maybe<&2, String>:
  match s:
    case SNil{}:
      None{}
    case _:
      Some{s}

def parse_neighbors(targets: List<&2, String>, +from: String, graph: Adjacency) -> Maybe<&2, Adjacency>:
  match targets:
    case Nil{}:
      Some{graph}
    case target <> tail:
      do Maybe<&2, Adjacency>:
        +to: String <- parse_label(String.trim(target))
        updated: Adjacency = add_neighbor(add_neighbor(graph, from, to), to, from)
        parse_neighbors(tail, from, updated)

def parse_line(line: String, parts: List<&2, String>, graph: Adjacency) -> Maybe<&2, Adjacency>:
  match line parts:
    case SNil{} _:
      Some{graph}
    case _ Con{from, Con{targets, Nil{}}}:
      do Maybe<&2, Adjacency>:
        label: String <- parse_label(String.trim(from))
        parse_neighbors(String.split(targets, ','), label, graph)
    case _ _:
      None{}

def parse_lines(lines: List<&2, String>, graph: Adjacency) -> Maybe<&2, Adjacency>:
  match lines:
    case Nil{}:
      Some{graph}
    case head <> tail:
      +line = String.trim(head)
      do Maybe<&2, Adjacency>:
        updated: Adjacency <- parse_line(line, String.split(line, '-'), graph)
        parse_lines(tail, updated)

def parsed_graph(parsed: Maybe<&2, Adjacency>) -> Adjacency:
  match parsed:
    case None{}:
      Map.new(&2, List<&2, String>)
    case Some{graph}:
      graph

def AdjacencyEntry() -> Data:
  +Sigma<String, _ => List<&2, String>>

def keep_node(drop: Bool, entry: AdjacencyEntry, graph: Adjacency) -> Adjacency:
  match drop:
    case True{}:
      graph
    case False{}:
      (node, neighbors) = entry
      Map.set(&2, List<&2, String>, graph, node, neighbors)

def degree(entry: AdjacencyEntry) -> Nat:
  (_, neighbors) = entry
  List.length(&2, String, neighbors)

def select_survivors(entries: List<&2, AdjacencyEntry>, graph: Adjacency) -> Adjacency:
  match entries:
    case Nil{}:
      graph
    case +entry <> tail:
      select_survivors(tail, keep_node(Nat.is_le(degree(entry), 3n), entry, graph))

def retain_neighbor(keep: Bool, node: String, tail: List<&2, String>) -> List<&2, String>:
  match keep:
    case True{}:
      node <> tail
    case False{}:
      tail

def remaining_neighbors(neighbors: List<&2, String>, +survivors: Adjacency) -> List<&2, String>:
  match neighbors:
    case Nil{}:
      Nil{}
    case +node <> tail:
      keep = Pair.snd(Adjacency, Bool, Map.has(&2, List<&2, String>, survivors, node))
      retain_neighbor(keep, node, remaining_neighbors(tail, survivors))

def prune_neighbors(entries: List<&2, AdjacencyEntry>, +survivors: Adjacency, graph: Adjacency) -> Adjacency:
  match entries:
    case Nil{}:
      graph
    case entry <> tail:
      (node, neighbors) = entry
      updated = Map.set(&2, List<&2, String>, graph, node, remaining_neighbors(neighbors, survivors))
      prune_neighbors(tail, survivors, updated)

def unwrap_layer(graph: Adjacency) -> Adjacency:
  empty = Map.new(&2, List<&2, String>)
  +survivors = select_survivors(Map.to_list(&2, List<&2, String>, graph), empty)
  prune_neighbors(Map.to_list(&2, List<&2, String>, survivors), survivors, Map.new(&2, List<&2, String>))

def cull_layers(fuel: Nat, done: Bool, graph: Adjacency) -> Adjacency:
  match fuel done:
    case 0n _:
      graph
    case 1n+rest True{}:
      graph
    case 1n+rest False{}:
      +next = unwrap_layer(graph)
      cull_layers(rest, Nat.is_le(Map.size(&2, List<&2, String>, next), 1n), next)

def show_entry(entry: AdjacencyEntry) -> String:
  (node, neighbors) = entry
  node ++ ": " ++ Nat.show(List.length(&2, String, neighbors))

def main() -> IO(Unit):
  do IO<Unit>:
    lines: List<&2, String> <- Resources.read_lines("./input.txt")
    +graph: Adjacency = parsed_graph(parse_lines(lines, Map.new(&2, List<&2, String>)))
    +size: Nat = Map.size(&2, List<&2, String>, graph)
    center: Adjacency = cull_layers(size, Nat.is_le(size, 1n), graph)
    IO.print(List.show(~&2, ~AdjacencyEntry, ~show_entry, Map.to_list(&2, List<&2, String>, center)))
