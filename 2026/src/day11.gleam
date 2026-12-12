import clip/opt
import gleam/bool
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/set
import gleam/string
import util/file
import util/parse
import util/time

const file: String = "input/day11.txt"

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

fn parse_calc(calc: String) -> fn(Int) -> Int {
  let pls = string.split_once(calc, " + ")
  case pls {
    Ok(#(before, after)) -> {
      use <- bool.lazy_guard(before == "acc", fn() {
        let adder = parse.int(after)
        fn(val) { val + adder }
      })
      let adder = parse.int(before)
      fn(val) { adder + val }
    }
    Error(Nil) -> {
      let assert Ok(#(before, after)) = string.split_once(calc, " - ")
      use <- bool.lazy_guard(before == "acc", fn() {
        let sub = parse.int(after)
        fn(val) { val - sub }
      })
      let sub = parse.int(before)
      fn(val) { sub - val }
    }
  }
}

fn parse_cond(cond: String) -> fn(Int) -> Bool {
  let greater_than = string.split_once(cond, " > ")
  case greater_than {
    Ok(#(_acc, than)) -> {
      let than = parse.int(than)
      fn(val) { val > than }
    }
    Error(Nil) -> {
      let assert Ok(#(_acc, than)) = string.split_once(cond, " < ")
      let than = parse.int(than)
      fn(val) { val < than }
    }
  }
}

fn parse_op(line: String) -> fn(Int) -> Int {
  let assert Ok(#(_acc, op)) = string.split_once(line, " = ")
  case string.split_once(op, " if ") {
    Ok(#(calc, cond)) -> {
      let calc = parse_calc(calc)
      let cond = parse_cond(cond)
      fn(val) {
        case cond(val) {
          True -> calc(val)
          False -> val
        }
      }
    }
    Error(Nil) -> {
      parse_calc(op)
    }
  }
}

pub fn part_1(content: String) -> Int {
  content
  |> string.split("\n")
  |> list.fold(2026, fn(acc, op) {
    let calc = parse_op(op)
    calc(acc)
  })
}

type Range {
  Range(from: Int, to: Int)
}

fn values(r: Range, v: Int) -> Int {
  use <- bool.guard(r.from <= v && v <= r.to, 1)
  0
}

fn range_splitter(
  cond: String,
  calc: fn(Int) -> Int,
) -> fn(Range) -> List(Range) {
  let greater_than = string.split_once(cond, " > ")
  case greater_than {
    Ok(#(_acc, than)) -> {
      let than = parse.int(than)
      fn(val: Range) {
        case val.from <= than, than < val.to {
          True, True -> {
            let before = Range(val.from, than)
            let after = Range(than + 1, val.to)
            [before, apply_calc(after, calc)]
          }
          False, True -> [apply_calc(val, calc)]
          _, _ -> [val]
        }
      }
    }
    Error(Nil) -> {
      let assert Ok(#(_acc, than)) = string.split_once(cond, " < ")
      let than = parse.int(than)
      fn(val: Range) {
        case val.from < than, than <= val.to {
          True, True -> {
            let before = Range(val.from, than - 1)
            let after = Range(than, val.to)
            [apply_calc(before, calc), after]
          }
          True, False -> [apply_calc(val, calc)]
          _, _ -> [val]
        }
      }
    }
  }
}

fn parse_op2(line: String) -> fn(Range) -> List(Range) {
  let assert Ok(#(_acc, op)) = string.split_once(line, " = ")
  case string.split_once(op, " if ") {
    Ok(#(calc, cond)) -> {
      let calc = parse_calc(calc)
      range_splitter(cond, calc)
    }
    Error(Nil) -> {
      let clc = parse_calc(op)
      fn(rn) { [apply_calc(rn, clc)] }
    }
  }
}

fn apply_calc(r: Range, calc: fn(Int) -> Int) -> Range {
  let f = simpl(calc(r.from))
  let t = simpl(calc(r.to))
  Range(int.min(f, t), int.max(f, t))
}

fn simpl(v: Int) -> Int {
  use <- bool.guard(v <= -inf_treshold, -infinity)
  use <- bool.guard(v >= inf_treshold, infinity)
  v
}

const infinity = 9_999_999_999_999_999_999_999

const inf_treshold = 999_999_999_999_999_999

pub fn part_2(content: String) -> Int {
  content
  |> string.split("\n")
  |> list.map(parse_op2)
  |> list.fold(dict.from_list([#(Range(-infinity, infinity), 1)]), fn(acc, op) {
    dict.fold(acc, dict.new(), fn(rs, k, v) {
      op(k)
      |> list.fold(rs, fn(d, rn) {
        dict.upsert(d, rn, fn(found) {
          case found {
            option.None -> v
            option.Some(found) -> found + v
          }
        })
      })
    })
  })
  |> dict.fold(0, fn(acc, k, v) { acc + values(k, 2026) * v })
}
