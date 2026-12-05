import gleam/bool
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day05.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

type Operation {
  Display(Int)
  Multiply(Int)
  Divide(Int)
  Replace(Int, Int)
  Octal
  Backspace
}

fn apply_operation(to: Int, operation: Operation, safely: Bool) -> Int {
  let applied = case operation {
    Display(value) ->
      { int.to_string(to) <> int.to_string(value) }
      |> parse.int

    Multiply(value) -> value * to
    Divide(value) -> to / value
    Replace(this, withthat) ->
      int.to_string(to)
      |> string.replace(
        each: int.to_string(this),
        with: int.to_string(withthat),
      )
      |> parse.int
    Octal -> int.to_base8(to) |> parse.int
    Backspace -> to / 10
  }
  use <- bool.guard(safely && applied > 9999, to)
  applied
}

fn to_operation(code: String) -> Operation {
  let raw = code |> string.drop_start(1) |> string.drop_end(1)
  use <- bool.guard(raw == "oct", Octal)
  use <- bool.guard(raw == "bksp", Backspace)
  use <- bool.lazy_guard(string.starts_with(raw, "*"), fn() {
    Multiply(string.drop_start(raw, 1) |> parse.int)
  })
  use <- bool.lazy_guard(string.starts_with(raw, "/"), fn() {
    Divide(string.drop_start(raw, 1) |> parse.int)
  })
  use <- bool.lazy_guard(string.contains(raw, "->"), fn() {
    let assert Ok(#(before, after)) = string.split_once(raw, "->")
    Replace(before |> parse.int, after |> parse.int)
  })

  Display(parse.int(raw))
}

fn try_operations(
  ops: List(Operation),
  depth: Int,
  current_value: Int,
) -> set.Set(Int) {
  use <- bool.guard(depth == 0, set.new())

  list.fold(ops, set.new(), fn(acc, op) {
    let applied = apply_operation(current_value, op, False)
    try_operations(ops, depth - 1, applied)
    |> set.union(acc)
    |> set.insert(applied)
  })
}

pub fn part_1(content: String) -> Int {
  string.split(content, " ")
  |> list.map(to_operation)
  |> try_operations(3, 0)
  |> set.fold(0, int.add)
}

fn buttons_push(
  ops: List(Operation),
  found: set.Set(Int),
  current_value: Int,
) -> set.Set(Int) {
  list.fold(ops, found, fn(acc, op) {
    let applied = apply_operation(current_value, op, True)
    use <- bool.guard(set.contains(acc, applied), acc)
    buttons_push(ops, set.insert(acc, applied), applied)
  })
}

pub fn part_2(content: String) -> Int {
  string.split(content, " ")
  |> list.map(to_operation)
  |> buttons_push(set.from_list([0]), 0)
  |> set.fold(0, int.add)
}
