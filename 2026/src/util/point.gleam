import gleam/int
import gleam/string
import util/parse

pub type Point {
  Point(x: Int, y: Int)
}

pub fn move(p: Point, x: Int, y: Int) -> Point {
  Point(p.x + x, p.y + y)
}

pub fn move_by(origin: Point, by: Point) -> Point {
  move(origin, by.x, by.y)
}

pub fn difference(between: Point, and: Point) -> Point {
  Point(between.x - and.x, between.y - and.y)
}

pub fn invert(this: Point) -> Point {
  Point(-this.x, -this.y)
}

pub fn to_string(point: Point) -> String {
  int.to_string(point.x) <> "," <> int.to_string(point.y)
}

pub fn zero() -> Point {
  Point(0, 0)
}

pub fn parse(point_str: String) -> Point {
  let assert Ok(#(left, right)) = string.split_once(point_str, ",")
  Point(parse.int(left), parse.int(right))
}

pub fn middle(between: Point, and: Point) -> Point {
  let bigx = int.max(between.x, and.x)
  let smallx = int.min(between.x, and.x)

  let bigy = int.max(between.y, and.y)
  let smally = int.min(between.y, and.y)

  Point(smallx + { bigx - smallx } / 2, smally + { bigy - smally } / 2)
}

pub const north = Point(0, -1)

pub const south = Point(0, 1)

pub const east = Point(1, 0)

pub const west = Point(-1, 0)

pub const cardinals = [south, north, west, east]
