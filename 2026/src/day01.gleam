import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/pair
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day01.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

pub fn part_1(file: String) -> Int {
  solve(file, fn(a, b) { int.compare(b.1, a.1) })
}

pub fn part_2(file: String) -> Int {
  solve(file, fn(a, b) { int.compare(a.1, b.1) })
}

fn solve(
  content: String,
  compare: fn(#(Int, Int), #(Int, Int)) -> order.Order,
) -> Int {
  content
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
