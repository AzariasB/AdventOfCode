import gleam/bool
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import util/file
import util/time

const file: String = "input/day04.txt"

const question_mark: Int = 63

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

fn matches(a: List(Int), b: List(Int)) -> Result(List(Int), Nil) {
  list.zip(a, b)
  |> list.map(fn(v) {
    let #(a, b) = v
    use <- bool.guard(a == question_mark, Ok(b))
    use <- bool.guard(b == question_mark || a == b, Ok(a))
    Error(Nil)
  })
  |> result.all
}

fn fits(base: List(Int), inside: List(Int)) -> Bool {
  use <- bool.guard(inside == [], True)
  case matches(base, inside) {
    Ok(res) -> fits(res, list.drop(inside, list.length(res)))
    Error(_) -> False
  }
}

fn required_instructions(bar_code: List(Int), trying: Int) -> Int {
  use <- bool.guard(trying >= list.length(bar_code), trying)
  let base = list.take(bar_code, trying)
  case fits(base, bar_code) {
    True -> trying
    False -> required_instructions(bar_code, trying + 1)
  }
}

pub fn part_1(content: String) -> Int {
  content
  |> string.split("\n")
  |> list.fold(0, fn(acc, str) {
    let bar_code =
      str |> string.to_utf_codepoints |> list.map(string.utf_codepoint_to_int)
    let diff_chars =
      list.fold(bar_code, set.new(), fn(acc, c) {
        case c == question_mark {
          True -> acc
          False -> set.insert(acc, c)
        }
      })
      |> set.size
    acc
    + case diff_chars {
      0 -> 1
      other -> required_instructions(bar_code, other)
    }
  })
}

pub fn part_2(content: String) -> Int {
  content
  |> string.replace("\n", "")
  |> string.to_utf_codepoints
  |> list.map(string.utf_codepoint_to_int)
  |> required_instructions(6)
  // 6 colors so at least six instructions
}
