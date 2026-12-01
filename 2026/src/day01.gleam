import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/string
import util/file
import util/parse

const file: String = "input/day01.txt"

pub fn main() {
  echo "Part 1: " <> { part_1(file) |> int.to_string() }
  echo "Part 2: " <> { part_2(file) |> int.to_string() }
}

pub fn part_1(file: String) -> Int {
  solve(file, fn(a, b) { int.compare(b.1, a.1) })
}

pub fn part_2(file: String) -> Int {
  solve(file, fn(a, b) { int.compare(a.1, b.1) })
}

fn solve(
  file: String,
  compare: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) -> Int {
  file
  |> file.read
  |> string.split("\n")
  |> list.map(parse.int)
  |> list.group(by: fn(i) { i })
  |> dict.map_values(with: fn(_, i) { list.length(i) })
  |> dict.to_list
  |> list.sort(compare)
  |> list.take(3)
  |> list.map(pair.first)
  |> int.product
}
