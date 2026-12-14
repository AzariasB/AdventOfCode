import gleam/bool
import gleam/dict
import gleam/io
import gleam/list
import gleam/pair
import gleam/result
import gleam/string
import util/distance.{type Distance}
import util/file
import util/parse
import util/point.{type Point, Point, cardinals}
import util/time

const file: String = "input/day12.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
}

type Room {
  Room(
    recursive_level: dict.Dict(Point, String),
    levels: dict.Dict(Int, Distance),
  )
}

const side = 18

const north_side = Point(9, 0)

const south_side = Point(9, side)

const east_side = Point(side, 9)

const west_side = Point(0, 9)

fn path_find(
  lab: dict.Dict(Point, Distance),
  current: Point,
  from: Point,
  path_cost: Int,
) -> dict.Dict(Point, Int) {
  use <- bool.guard(
    current.x < 0 || current.x > side || current.y < 0 || current.y > side,
    dict.new(),
  )
  let coming_from_direction = point.difference(from, current)
  let my_distances = dict.get(lab, current) |> parse.unwrap

  let additional_last = fn(dir) -> Int {
    my_distances
    |> distance.distance_between(coming_from_direction, dir)
    |> result.unwrap(0)
  }

  use <- bool.lazy_guard(current == north_side && path_cost > 0, fn() {
    dict.from_list([#(point.north, path_cost + additional_last(point.north))])
  })
  use <- bool.lazy_guard(current == east_side && path_cost > 0, fn() {
    dict.from_list([#(point.east, path_cost + additional_last(point.east))])
  })
  use <- bool.lazy_guard(current == south_side && path_cost > 0, fn() {
    dict.from_list([#(point.south, path_cost + additional_last(point.south))])
  })
  use <- bool.lazy_guard(current == west_side && path_cost > 0, fn() {
    dict.from_list([#(point.west, path_cost + additional_last(point.west))])
  })

  point.cardinals
  |> list.filter(fn(v) { v != coming_from_direction })
  |> list.fold(dict.new(), fn(acc, dir) {
    let mv = point.move_by(current, dir)
    let current_distance =
      distance.distance_between(my_distances, coming_from_direction, dir)
    case current_distance {
      Error(Nil) -> acc
      Ok(dist) ->
        path_find(lab, mv, current, path_cost + dist)
        |> dict.merge(acc)
    }
  })
}

fn path_find_from(
  labyrinth: dict.Dict(Point, Distance),
  direction: Point,
) -> dict.Dict(Point, Int) {
  let #(origin, position) = case direction.x, direction.y {
    _, -1 -> #(point.move_by(north_side, point.north), north_side)
    _, 1 -> #(point.move_by(south_side, point.south), south_side)
    1, _ -> #(point.move_by(east_side, point.east), east_side)
    -1, _ -> #(point.move_by(west_side, point.west), west_side)
    _, _ -> panic as { "Unknown direction" <> string.inspect(direction) }
  }
  path_find(labyrinth, position, origin, 0)
}

fn calculate_paths_costs(
  labyrinth: dict.Dict(Point, Distance),
  directions: List(Point),
) -> Distance {
  use <- bool.guard(list.is_empty(directions), dict.new())
  let assert [nxt_direction, ..rest] = directions

  let founds = path_find_from(labyrinth, nxt_direction)

  dict.fold(founds, dict.new(), fn(acc, to, v) {
    distance.add_distance(acc, nxt_direction, to, v)
  })
  |> distance.merge_distances(calculate_paths_costs(labyrinth, rest))
}

fn parse_full_room(full_room: String) -> #(String, Room) {
  let assert [name, recursive, mundane] = full_room |> string.split("\n\n")
  let assert Ok(name) = string.replace(name, "\":", "") |> string.last

  let recursive =
    recursive
    |> string.split("\n")
    |> list.index_fold(dict.new(), fn(acc, v, y) {
      v
      |> string.to_graphemes
      |> list.index_fold(acc, fn(acc, c, x) { dict.insert(acc, Point(x, y), c) })
    })

  let mundane =
    mundane
    |> string.split("\n")
    |> list.index_fold(dict.new(), fn(acc, v, y) {
      v
      |> string.to_graphemes
      |> list.index_fold(acc, fn(acc, c, x) {
        dict.insert(acc, Point(x, y), case c {
          "." ->
            point.cardinals
            |> list.fold(dict.new(), fn(dirs, from) {
              point.cardinals
              |> list.fold(dirs, fn(dirs, to) {
                case from == to {
                  True -> dirs
                  False -> distance.add_distance(dirs, from, to, 1)
                }
              })
            })
          _ -> dict.new()
        })
      })
    })

  let mundane_room = calculate_paths_costs(mundane, cardinals)

  #(
    name,
    Room(
      recursive_level: recursive,
      levels: dict.from_list([#(0, mundane_room)]),
    ),
  )
}

fn room_distance_cost(
  building: dict.Dict(String, Room),
  room_name: String,
  level: Int,
) -> #(dict.Dict(String, Room), Distance) {
  let room = building |> dict.get(room_name) |> parse.unwrap
  let searched_level = room.levels |> dict.get(level)
  case searched_level {
    Ok(found) -> #(building, found)
    Error(Nil) -> {
      let #(building, map) =
        room.recursive_level
        |> dict.fold(#(building, dict.new()), fn(acc, pos, r_name) {
          let #(building, map) = acc
          let #(building, dist) =
            room_distance_cost(building, r_name, level - 1)
          #(building, dict.insert(map, pos, dist))
        })
      let m_distances = calculate_paths_costs(map, cardinals)
      let nw_room =
        Room(
          room.recursive_level,
          levels: dict.insert(room.levels, level, m_distances),
        )

      #(building |> dict.insert(room_name, nw_room), m_distances)
    }
  }
}

pub fn part_1(content: String) -> Int {
  {
    content
    |> string.split("\n\n\n")
    |> list.map(parse_full_room)
    |> dict.from_list
    |> room_distance_cost("T", 9)
    |> pair.second
    |> dict.get(point.west)
    |> parse.unwrap
    |> dict.get(point.east)
    |> parse.unwrap
  }
  - 1
}
