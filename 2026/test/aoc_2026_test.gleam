import day01
import day02
import gleeunit
import util/file

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn day01_test() {
  let content = file.read("./input/day01.txt")
  assert day01.part_1(content) == 76_923_790
  assert day01.part_2(content) == 117_046_800
}

pub fn day02_test() {
  let content = file.read("./input/day02.txt")
  assert day02.part_1(content) == 3714
  assert day02.part_2(content) == 6097
}
