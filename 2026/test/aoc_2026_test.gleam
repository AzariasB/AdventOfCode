import day01
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn day01_test() {
  assert day01.part_1("./input/day01.txt") == 76_923_790
  assert day01.part_2("./input/day01.txt") == 117_046_800
}
