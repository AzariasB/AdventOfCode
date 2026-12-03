pub type Point {
  Point(x: Int, y: Int)
}

pub fn move(p: Point, x: Int, y: Int) -> Point {
  Point(p.x + x, p.y + y)
}

pub fn zero() -> Point {
  Point(0, 0)
}
