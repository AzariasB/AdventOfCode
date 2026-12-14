import gleam/dict
import gleam/option
import gleam/result
import util/point

pub type Distance =
  dict.Dict(point.Point, dict.Dict(point.Point, Int))

pub fn add_distance(
  into: Distance,
  from: point.Point,
  to: point.Point,
  dist: Int,
) -> Distance {
  into
  |> dict.upsert(from, fn(exists) {
    case exists {
      option.Some(found) -> dict.insert(found, to, dist)
      option.None -> dict.from_list([#(to, dist)])
    }
  })
  |> dict.upsert(to, fn(exists) {
    case exists {
      option.Some(found) -> dict.insert(found, from, dist)
      option.None -> dict.from_list([#(from, dist)])
    }
  })
}

pub fn distance_between(
  map: Distance,
  from: point.Point,
  to: point.Point,
) -> Result(Int, Nil) {
  use sub <- result.try(dict.get(map, from))
  dict.get(sub, to)
}

pub fn merge_distances(distance_a: Distance, distance_b: Distance) -> Distance {
  dict.combine(distance_a, distance_b, fn(a, b) { dict.merge(a, b) })
}
