import gleam/bool
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/result
import gleam/set
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day06.txt"

type Graph =
  dict.Dict(Int, set.Set(Int))

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

fn add_edge(graph: Graph, from: Int, to: Int) -> Graph {
  dict.upsert(graph, from, fn(val) {
    option.unwrap(val, set.new()) |> set.insert(to)
  })
  |> dict.upsert(to, fn(val) {
    option.unwrap(val, set.new()) |> set.insert(from)
  })
}

fn parse_edges(line: String) -> #(Int, set.Set(Int)) {
  let assert Ok(#(before, after)) = string.split_once(line, "-")
  let targets = string.split(after, ",") |> list.map(parse.int) |> set.from_list

  #(parse.int(before), targets)
}

fn is_corner(graph: Graph, node: Int) -> Bool {
  dict.get(graph, node) |> result.unwrap(set.new()) |> set.size == 2
}

fn is_border(graph: Graph, node: Int) -> Bool {
  dict.get(graph, node) |> result.unwrap(set.new()) |> set.size == 3
}

fn find_center_impl(
  graph: Graph,
  history: dict.Dict(Int, Int),
  next: set.Set(Int),
  current_value: Int,
) -> Int {
  let seen_nodes = history |> dict.keys |> set.from_list
  let #(nw_nexts, nw_hist) =
    next
    |> set.fold(#(set.new(), history), fn(acc, v) {
      let #(next_batch, history) = acc
      let ngh = dict.get(graph, v) |> result.unwrap(set.new())
      let nws = set.difference(ngh, seen_nodes)
      let nw_history =
        nws
        |> set.fold(history, fn(acc, v) {
          dict.upsert(acc, v, fn(found) {
            found |> option.unwrap(current_value) |> int.min(current_value)
          })
        })
      #(set.union(next_batch, nws), nw_history)
    })
  use <- bool.lazy_guard(nw_nexts |> set.is_empty, fn() {
    let assert Ok(found) = next |> set.to_list |> list.first
    found
  })
  find_center_impl(graph, nw_hist, nw_nexts, current_value + 1)
}

fn find_center(graph: Graph) -> Int {
  let borders =
    graph
    |> dict.keys
    |> list.filter(fn(k) { is_border(graph, k) })
  let history =
    borders
    |> list.map(fn(v) { #(v, 0) })
    |> dict.from_list
  find_center_impl(graph, history, borders |> set.from_list, 1)
}

pub fn part_1(content: String) -> Int {
  content
  |> string.split("\n")
  |> list.map(parse_edges)
  |> list.fold(dict.new(), fn(acc, edge) {
    let #(from, dests) = edge
    dests
    |> set.fold(acc, fn(graph, dest) { add_edge(graph, from, dest) })
  })
  |> find_center
}

fn draw_border(
  graph: Graph,
  knowns: set.Set(Int),
  current: Int,
) -> set.Set(Int) {
  use <- bool.guard(set.contains(knowns, current), knowns)
  let assert Ok(ngh) = dict.get(graph, current)
  set.fold(ngh, knowns |> set.insert(current), fn(acc, v) {
    case is_border(graph, v), is_corner(graph, v) {
      True, False -> {
        draw_border(graph, acc, v)
      }
      False, True -> set.insert(acc, v)
      _, _ -> acc
    }
  })
}

fn assign_coordinates(
  graph: Graph,
  knowns: dict.Dict(Int, Int),
  next: set.Set(Int),
  current_value: Int,
) -> dict.Dict(Int, Int) {
  use <- bool.guard(set.is_empty(next), knowns)
  let #(nw_hist, nw_nexts) =
    set.fold(next, #(knowns, set.new()), fn(acc, v) {
      let #(h, nexts) = acc
      let nw_hist = dict.insert(h, v, current_value)
      let assert Ok(ngh) = dict.get(graph, v)
      let nw_nexts = set.filter(ngh, fn(v) { !dict.has_key(knowns, v) })
      #(nw_hist, set.union(nw_nexts, nexts))
    })
  assign_coordinates(graph, nw_hist, nw_nexts, current_value + 1)
}

fn map_coordinates(
  coordinates_a: dict.Dict(Int, Int),
  coordinates_b: dict.Dict(Int, Int),
  value: Int,
) -> #(Int, Int) {
  // Manually calculated for my case, might not work for other squares
  let assert Ok(c1) = dict.get(coordinates_a, value)
  let assert Ok(c2) = dict.get(coordinates_b, value)

  #(61 - c2, 67 - c1)
}

pub fn part_2(content: String) -> String {
  let graph =
    content
    |> string.split("\n")
    |> list.map(parse_edges)
    |> list.fold(dict.new(), fn(acc, edge) {
      let #(from, dests) = edge
      dests
      |> set.fold(acc, fn(graph, dest) { add_edge(graph, from, dest) })
    })
  let assert Ok(corner) =
    graph
    |> dict.keys
    |> list.filter(fn(k) { is_corner(graph, k) })
    |> list.first

  let assert [border_a, border_b] =
    dict.get(graph, corner) |> result.unwrap(set.new()) |> set.to_list
  let ba = draw_border(graph, set.from_list([corner]), border_a)
  let bb = draw_border(graph, set.from_list([corner]), border_b)
  let coordinates_a = assign_coordinates(graph, dict.new(), ba, 0)
  let coordinates_b = assign_coordinates(graph, dict.new(), bb, 0)

  let #(x, y) = map_coordinates(coordinates_a, coordinates_b, 2026)
  int.to_string(x) <> "," <> int.to_string(y)
}
