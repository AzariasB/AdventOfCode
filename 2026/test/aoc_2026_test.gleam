import day01
import day02
import day03
import day04
import day05
import day06
import day07
import day08
import day09
import day10
import day11
import day12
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

pub fn day03_test() {
  let content = file.read("./input/day03.txt")
  assert day03.part_1(content) == 340
  assert day03.part_2(content) == 1353
}

pub fn day04_test() {
  let content = file.read("./input/day04.txt")
  assert day04.part_1(content) == 8001
  assert day04.part_2(content) == 1597
}

pub fn day05_test() {
  let content = file.read("./input/day05.txt")
  assert day05.part_1(content) == 19_411
  assert day05.part_2(content) == 40_602_650
}

pub fn day06_test() {
  let content = file.read("./input/day06.txt")
  assert day06.part_1(content) == 887
  assert day06.part_2(content) == "30,53"
}

pub fn day07_test() {
  let content = file.read("./input/day07.txt")
  assert day07.part_1(content) == "14478,11722"
  assert day07.part_2(content) == "15654,19830"
}

pub fn day08_test() {
  let content = file.read("./input/day08.txt")
  assert day08.part_1(content) == "hgtdcwscvstdcvhg"
  assert day08.part_2(content) == "tsvcwshgcdcwshgt"
}

pub fn day09_test() {
  let content = file.read("./input/day09.txt")
  assert day09.part_1(content) == 7_958_330_233
  assert day09.part_2(content) == 8_738_057_346
}

pub fn day10_test() {
  let content = file.read("./input/day10.txt")
  assert day10.part_1(content) == 36_480_204_800
  assert day10.part_2(content) == 725_529_600
}

pub fn day11_test() {
  let content = file.read("./input/day11.txt")
  assert day11.part_1(content) == 11_683_170_268
  assert day11.part_2(content) == 155_439_761_028_580
}

pub fn day12_test() {
  let content = file.read("./input/day12.txt")
  assert day12.part_1(content) == 0
  assert day12.part_2(content) == 0
}
