import gleam/bool
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import util/file
import util/point
import util/time

const file: String = "input/day03.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

fn tree_positions(grid: List(String)) -> set.Set(point.Point) {
  grid
  |> list.index_map(fn(line, y) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(c, x) {
      case c == "#" {
        True -> Ok(point.Point(x, y))
        False -> Error(Nil)
      }
    })
    |> result.values
  })
  |> list.flatten
  |> set.from_list
}

fn count_squares(
  origin: point.Point,
  grid: set.Set(point.Point),
  side: Int,
  rotated: Bool,
) -> Int {
  use <- bool.guard(side == 0, return: 0)
  let oposite = point.move(origin, side, side)
  let right = point.move(origin, side, 0)
  let bottom = point.move(origin, 0, side)
  let current = case
    set.contains(grid, oposite)
    && set.contains(grid, right)
    && set.contains(grid, bottom)
  {
    True -> 1
    False -> 0
  }
  let with_rotated =
    current
    + case rotated {
      True -> rotated_squares(origin, grid, side, 1)
      False -> 0
    }
  with_rotated + count_squares(origin, grid, side - 1, rotated)
}

fn rotated_squares(
  origin: point.Point,
  grid: set.Set(point.Point),
  side: Int,
  rotation: Int,
) -> Int {
  use <- bool.guard(side == rotation, return: 0)
  let right = point.move(origin, side - rotation, rotation)
  let oposite = point.move(right, -rotation, side - rotation)
  let bottom = point.move(origin, -rotation, side - rotation)
  let current = case
    set.contains(grid, oposite)
    && set.contains(grid, right)
    && set.contains(grid, bottom)
  {
    True -> 1
    False -> 0
  }
  current + rotated_squares(origin, grid, side, rotation + 1)
}

pub fn part_1(content: String) -> Int {
  let grid = string.split(content, "\n")
  let height = list.length(grid)
  let width = grid |> list.first |> result.unwrap("") |> string.length
  let tree_map = tree_positions(grid)

  tree_map
  |> set.fold(0, fn(acc, p) {
    let start_side = int.min(width - 1 - p.x, height - 1 - p.y)
    acc + count_squares(p, tree_map, start_side, False)
  })
}

pub fn part_2(content: String) -> Int {
  let grid = string.split(content, "\n")
  let height = list.length(grid)
  let width = grid |> list.first |> result.unwrap("") |> string.length
  let tree_map = tree_positions(grid)

  tree_map
  |> set.fold(0, fn(acc, p) {
    let start_side = int.max(width - 1 - p.x, height - 1 - p.y)
    acc + count_squares(p, tree_map, start_side, True)
  })
}
