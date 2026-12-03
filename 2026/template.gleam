import gleam/int
import gleam/io
import gleam/list
import gleam/result
import util/file
import util/parse
import util/time

const file: String = "input/dayXX.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  // io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

pub fn part_1(content: String) -> Int {
  0
}

pub fn part_2(content: String) -> Int {
  0
}
