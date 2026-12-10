import gleam/bool
import gleam/dict.{type Dict}
import gleam/io
import gleam/list
import gleam/pair
import gleam/set.{type Set}
import gleam/string
import util/file
import util/time

const file: String = "input/day09.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

type Dir {
  East
  West
  South
  North
}

type Pos =
  #(Int, Int)

type Grid =
  Dict(Pos, Set(Dir))

fn opposite(d: Dir) -> Dir {
  case d {
    East -> West
    West -> East
    South -> North
    North -> South
  }
}

fn step(p: Pos, d: Dir) -> Pos {
  case d {
    East -> #(p.0 + 1, p.1)
    West -> #(p.0 - 1, p.1)
    South -> #(p.0, p.1 + 1)
    North -> #(p.0, p.1 - 1)
  }
}

fn tile(c: String) -> Set(Dir) {
  case c {
    "#" -> set.new()
    "." -> set.from_list([East, West, South, North])
    "|" -> set.from_list([South, North])
    "-" -> set.from_list([East, West])
    "F" -> set.from_list([East, South])
    "7" -> set.from_list([West, South])
    "L" -> set.from_list([East, North])
    "J" -> set.from_list([West, North])
    _ -> panic as { "unknown tile: " <> c }
  }
}

fn costs() -> List(#(Set(Dir), Int)) {
  [
    #(tile("|"), 2),
    #(tile("-"), 3),
    #(tile("F"), 5),
    #(tile("7"), 7),
    #(tile("L"), 11),
    #(tile("J"), 13),
  ]
}

fn parse(input: String) -> #(List(Pos), Grid) {
  let cells =
    input
    |> string.split("\n")
    |> list.index_map(fn(row, y) {
      row
      |> string.trim
      |> string.to_graphemes
      |> list.index_map(fn(c, x) { #(#(x, y), tile(c)) })
    })
    |> list.flatten
  #(list.map(cells, pair.first), dict.from_list(cells))
}

fn follow(grid: Grid, f: Pos, back: Dir) -> Pos {
  case dict.get(grid, f) {
    Ok(ds) ->
      case set.size(ds) == 2 {
        True ->
          case set.to_list(set.delete(ds, back)) {
            [d, ..] -> follow(grid, step(f, d), opposite(d))
            [] -> f
          }
        False -> f
      }
    Error(_) -> f
  }
}

fn refine(grid: Grid, part: Int, p: Pos) -> Grid {
  let assert Ok(ds) = dict.get(grid, p)
  use <- bool.guard(set.size(ds) <= 2, grid)

  let np =
    set.filter(ds, fn(d) {
      case dict.get(grid, step(p, d)) {
        Ok(nds) -> set.contains(nds, opposite(d))
        Error(_) -> False
      }
    })
  let nk =
    set.filter(np, fn(d) {
      case dict.get(grid, step(p, d)) {
        Ok(nds) -> set.size(nds) == 2
        Error(_) -> False
      }
    })
  let nsize = set.size(np)
  let np = case set.to_list(nk) {
    [_, _] -> nk
    [d] if { part == 2 && nsize > 2 } -> {
      let f = follow(grid, step(p, d), opposite(d))
      set.filter(np, fn(e) { step(p, e) != f })
    }
    _ -> np
  }
  dict.insert(grid, p, np)
}

fn fixpoint(grid: Grid, order: List(Pos), part: Int) -> Grid {
  let next = list.fold(order, grid, fn(g, p) { refine(g, part, p) })
  case next == grid {
    True -> grid
    False -> fixpoint(next, order, part)
  }
}

fn score(grid: Grid) -> Int {
  let table = costs()
  dict.fold(grid, 0, fn(acc, p, ds) {
    list.fold(table, acc, fn(acc, entry) {
      let #(dirs, cost) = entry
      case ds == dirs {
        True -> acc + cost * { 1 + 1000 * p.0 + p.1 }
        False -> acc
      }
    })
  })
}

pub fn part_1(content: String) -> Int {
  let #(order, grid) = parse(content)
  fixpoint(grid, order, 1) |> score
}

pub fn part_2(content: String) -> Int {
  let #(order, grid) = parse(content)
  fixpoint(grid, order, 1) |> fixpoint(order, 2) |> score
}
