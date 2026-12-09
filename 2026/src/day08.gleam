import gleam/bool
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day08.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

type PasswordGenerator {
  PasswordGenerator(
    seed: List(UtfCodepoint),
    start: Int,
    length: Int,
    cursor: Int,
  )
}

fn to_gen(data: String, start_padding: Int) -> PasswordGenerator {
  let assert [seed, start, length] = data |> string.split("\n")
  let assert Ok(seed) = string.split(seed, " ") |> list.last
  let assert Ok(start) = string.split(start, " ") |> list.last
  let assert Ok(length) = string.split(length, " ") |> list.last

  PasswordGenerator(
    seed |> string.to_utf_codepoints,
    { start |> parse.int } + start_padding,
    length |> parse.int,
    0,
  )
}

fn resolve(seed: String, position: Int) -> String {
  let s_l = seed |> string.length
  use <- bool.guard(position < s_l, seed |> string.slice(position, 1))
  let assert Ok(sqrt) = int.square_root(8 * { position - s_l } + 1)
  let step_generator = { { sqrt -. 1.0 } /. 2.0 } |> float.floor |> float.round
  let max_of_prev = { s_l } + { step_generator * { step_generator + 1 } } / 2
  let j = position - max_of_prev
  resolve(seed, { 2 * step_generator } - j)
}

pub fn part_1(content: String) -> String {
  let gen = to_gen(content, 0)

  let begin = gen.start - 1
  let end = begin + gen.length
  int.range(begin, end, [], fn(acc, v) {
    list.append(acc, [resolve(gen.seed |> string.from_utf_codepoints, v)])
  })
  |> string.join("")
}

const forgot_to_tell: Int = 100_000_000_000_000

pub fn part_2(content: String) -> String {
  let gen = to_gen(content, forgot_to_tell)

  let begin = gen.start - 1
  let end = begin + gen.length
  int.range(begin, end, [], fn(acc, v) {
    list.append(acc, [resolve(gen.seed |> string.from_utf_codepoints, v)])
  })
  |> string.join("")
}
