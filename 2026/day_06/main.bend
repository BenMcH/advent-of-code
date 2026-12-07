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

def corners(entries: List<&2, AdjacencyEntry>) -> List<&2, String>:
  match entries:
    case Nil{}:
      []
    case entry <> tail:
      (node, neighbors) = entry
      retain_neighbor(Nat.is_eq(List.length(&2, String, neighbors), 2n), node, corners(tail))

def Distances() -> Data:
  Map<&2, Nat>

def Frontier() -> Type:
  List<&2, String> & Distances

def visit_neighbor(found: Distances & Bool, +node: String, distance: Nat, pending: List<&2, String>) -> Frontier:
  match found:
    case (seen, True{}):
      (pending, seen)
    case (seen, False{}):
      (node <> pending, Map.set(&2, Nat, seen, node, distance))

def visit_neighbors(neighbors: List<&2, String>, +distance: Nat, state: Frontier) -> Frontier:
  match neighbors:
    case Nil{}:
      state
    case +node <> tail:
      (pending, seen) = state
      visit_neighbors(tail, distance, visit_neighbor(Map.has(&2, Nat, seen, node), node, distance, pending))

def neighbors_of(graph: Adjacency, node: String) -> List<&2, String>:
  Pair.snd(Adjacency, List<&2, String>, Map.get(List<&2, String>, [], graph, node))

def visit_frontier(nodes: List<&2, String>, +graph: Adjacency, +distance: Nat, state: Frontier) -> Frontier:
  match nodes:
    case Nil{}:
      state
    case node <> tail:
      visit_frontier(tail, graph, distance, visit_neighbors(neighbors_of(graph, node), distance, state))

def bfs_layers(fuel: Nat, state: Frontier, +graph: Adjacency, +distance: Nat) -> Distances:
  match fuel state:
    case 0n Tuple{_, seen}:
      seen
    case 1n+rest Tuple{Nil{}, seen}:
      seen
    case 1n+rest Tuple{nodes, seen}:
      bfs_layers(rest, visit_frontier(nodes, graph, distance, ([], seen)), graph, 1n+distance)

def distances(+graph: Adjacency, +start: String) -> Distances:
  seen = Map.set(&2, Nat, Map.new(&2, Nat), start, 0n)
  bfs_layers(Map.size(&2, List<&2, String>, graph), ([start], seen), graph, 1n)

def distance_to(seen: Distances, node: String) -> Nat:
  Pair.snd(Distances, Nat, Map.get(Nat, 0n, seen, node))

type Point is Data:
  Point{x: Nat, y: Nat}

def grid_point(+a: Nat, b: Nat, width: Nat) -> Point:
  +x = ((width + a - b) / 2n : Nat)
  Point{x, (a - x : Nat)}

def locate(a: Distances, b: Distances, width: Nat, +node: String) -> Point:
  grid_point(distance_to(a, node), distance_to(b, node), width)

type Orientation is Data:
  Orientation{swap: Bool, flip_x: Bool, flip_y: Bool}

def reflect(flip: Bool, coordinate: Nat, width: Nat) -> Nat:
  match flip:
    case True{}:
      (width - coordinate : Nat)
    case False{}:
      coordinate

def orient(o: Orientation, point: Point, +width: Nat) -> Point:
  match o point:
    case Orientation{False{}, fx, fy} Point{x, y}:
      Point{reflect(fx, x, width), reflect(fy, y, width)}
    case Orientation{True{}, fx, fy} Point{x, y}:
      Point{reflect(fx, y, width), reflect(fy, x, width)}

# Compare translated anchors by moving the subtraction to the other side.
def anchor_matches(origin: Point, local: Point, expected: Point) -> Bool:
  match origin local expected:
    case Point{ox, oy} Point{x, y} Point{ex, ey}:
      Nat.is_eq((47n + x : Nat), (ex + ox : Nat))
      && Nat.is_eq((30n + y : Nat), (ey + oy : Nat))

def translated_target(origin: Point, target: Point) -> String:
  match origin target:
    case Point{ox, oy} Point{x, y}:
      Nat.show((47n + x - ox : Nat)) ++ "," ++ Nat.show((30n + y - oy : Nat))

def do_orientation(matches: Bool, origin: Point, target: Point, fallback: String) -> String:
  match matches:
    case True{}:
      translated_target(origin, target)
    case False{}:
      fallback

def try_orientations(
  choices: List<&2, Orientation>, +width: Nat, +one: Point, +two: Point, +three: Point, +target: Point
) -> String:
  match choices:
    case Nil{}:
      "No orientation matches the anchors"
    case +o <> tail:
      +origin = orient(o, one, width)
      matches = anchor_matches(origin, orient(o, two, width), Point{29n, 59n})
             && anchor_matches(origin, orient(o, three, width), Point{56n, 35n})
      do_orientation(matches, origin, orient(o, target, width), try_orientations(tail, width, one, two, three, target))

def closer_corner(first_is_closer: Bool, first: String, second: String) -> String:
  match first_is_closer:
    case True{}:
      first
    case False{}:
      second

def locate_target(corner_nodes: List<&2, String>, +graph: Adjacency) -> String:
  match corner_nodes:
    case a <> +b <> +c <> _:
      +from_a = distances(graph, a)
      +adjacent = closer_corner(Nat.is_le(distance_to(from_a, b), distance_to(from_a, c)), b, c)
      +width = distance_to(from_a, adjacent)
      +from_b = distances(graph, adjacent)
      try_orientations(
        [Orientation{False{}, False{}, False{}}, Orientation{False{}, False{}, True{}},
         Orientation{False{}, True{}, False{}}, Orientation{False{}, True{}, True{}},
         Orientation{True{}, False{}, False{}}, Orientation{True{}, False{}, True{}},
         Orientation{True{}, True{}, False{}}, Orientation{True{}, True{}, True{}}],
        width, locate(from_a, from_b, width, "1"), locate(from_a, from_b, width, "2"),
        locate(from_a, from_b, width, "3"), locate(from_a, from_b, width, "2026"))
    case _:
      "Could not find grid corners"

def main() -> IO(Unit):
  do IO<Unit>:
    lines: List<&2, String> <- Resources.read_lines("./input.txt")
    +graph: Adjacency = parsed_graph(parse_lines(lines, Map.new(&2, List<&2, String>)))
    +size: Nat = Map.size(&2, List<&2, String>, graph)
    center: Adjacency = cull_layers(size, Nat.is_le(size, 1n), graph)
    IO.print(List.show(~&2, ~AdjacencyEntry, ~show_entry, Map.to_list(&2, List<&2, String>, center)))
    IO.print(locate_target(corners(Map.to_list(&2, List<&2, String>, graph)), graph))
