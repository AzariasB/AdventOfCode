import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day02.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: " <> time.runtime(part_1, file_content))
  io.println("Part 2: " <> time.runtime(part_2, file_content))
}

fn distances_dict() -> dict.Dict(#(String, String), Int) {
  let base = "roygbvroygbv"
  let order = string.to_graphemes(base)
  list.combinations(order, 2)
  |> list.unique
  |> list.map(fn(doubles) {
    let assert [a, b, ..] = doubles
    let from = result.unwrap(parse.index_of(base, a), 0)
    let to = result.unwrap(parse.index_of(base, b), 0)
    let final_dist = case int.compare(from, to) {
      order.Eq -> result.unwrap(parse.rindex_of(base, b), 0) - from
      order.Gt -> result.unwrap(parse.rindex_of(base, b), 0) - from
      order.Lt -> to - from
    }
    #(#(a, b), final_dist)
  })
  |> dict.from_list
}

pub fn part_1(content: String) -> Int {
  let distances = distances_dict()
  { "r" <> content }
  |> string.to_graphemes
  |> list.window_by_2
  |> list.map(fn(b) { dict.get(distances, b) |> result.unwrap(0) })
  |> int.sum
}

pub fn part_2(content: String) -> Int {
  let order = "rvbgyo"
  content
  |> string.to_graphemes
  |> list.sort(by: fn(a, b) {
    int.compare(
      parse.index_of(order, a) |> result.unwrap(0),
      parse.index_of(order, b) |> result.unwrap(0),
    )
  })
  |> string.join("")
  |> part_1
}
