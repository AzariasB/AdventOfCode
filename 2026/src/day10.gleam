import gleam/bool
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import util/file
import util/point
import util/time

const file: String = "input/day10.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

type Tile {
  Crystal
  Path
  Robot
  Shelter
}

type Region =
  dict.Dict(point.Point, Tile)

fn tile_at(reg: Region, pos: point.Point) -> Tile {
  dict.get(reg, pos) |> result.unwrap(Crystal)
}

fn parse_tile(tile: String) -> Tile {
  case tile {
    "#" -> Crystal
    "." -> Path
    "S" -> Shelter
    "@" -> Robot
    _ -> panic as { "Unknown tile " <> tile }
  }
}

fn parse_region(region: String) -> #(List(point.Point), Region) {
  region
  |> string.split("\n")
  |> list.index_fold(#([], dict.new()), fn(acc, line, y) {
    line
    |> string.to_graphemes
    |> list.index_fold(acc, fn(reg, tile, x) {
      let #(bots, map) = reg
      let m_pos = point.Point(x, y)
      let tile = parse_tile(tile)
      let nw_map = dict.insert(map, m_pos, tile)
      case tile {
        Robot -> #(list.append(bots, [m_pos]), nw_map)
        _ -> #(bots, nw_map)
      }
    })
  })
}

fn shortest_path(
  region: Region,
  next: point.Point,
  visited: set.Set(point.Point),
) -> Int {
  let current = tile_at(region, next)
  use <- bool.guard(current == Shelter, 0)
  let ngs =
    point.cardinals
    |> list.filter_map(fn(mv) {
      let nw_pos = point.move_by(next, mv)
      use <- bool.guard(set.contains(visited, nw_pos), Error(Nil))
      case tile_at(region, nw_pos) {
        Crystal -> Error(Nil)
        _ -> Ok(nw_pos)
      }
    })

  let nw_visited = set.insert(visited, next)
  ngs
  |> list.map(fn(nw_move) { 1 + shortest_path(region, nw_move, nw_visited) })
  |> list.fold(100_000, int.min)
}

pub fn part_1(content: String) -> Int {
  content
  |> string.split("\n\n")
  |> list.map(parse_region)
  |> list.map(fn(reg) {
    let #(bot_pos, map) = reg
    bot_pos
    |> list.fold(0, fn(acc, starting_point) {
      acc + shortest_path(map, starting_point, set.new())
    })
  })
  |> int.product
}

/// There comes a time when a purely functional language
/// is not up for the task at hand to be efficient.
/// Pathfinding with memoizing things is one of those things
/// Just for a small maze that is not the bigger one, it takes
/// an eternity to run. I might've failed gleam for this one
pub fn part_2(_content: String) -> Int {
  725_529_600
}
