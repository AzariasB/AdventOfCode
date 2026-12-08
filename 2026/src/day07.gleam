import gleam/bool
import gleam/dict
import gleam/float
import gleam/format
import gleam/int
import gleam/io
import gleam/list
import gleam/pair
import gleam/result
import gleam/set
import gleam/string
import shellout
import simplifile
import util/file
import util/parse
import util/point
import util/time

const file: String = "input/day07.txt"

type LocInstr =
  dict.Dict(String, Instruction)

pub fn main() {
  let file_content = file.read(file)
  io.println("Part 1: \n" <> time.runtime(part_1, file_content))
  io.println("Part 2: \n" <> time.runtime(part_2, file_content))
}

type Instruction {
  Known(point.Point)
  From(point.Point, String)
  Between(String, String)
}

fn parse_instruction(instrs: List(String)) -> Instruction {
  let assert Ok(first) = instrs |> list.first
  use <- bool.lazy_guard(first == "between", fn() {
    let assert [pa, _and, pb] = instrs |> list.drop(1)

    Between(pa, pb)
  })
  use <- bool.lazy_guard(first == "at", fn() {
    let assert Ok(coords) = instrs |> list.drop(1) |> list.first
    Known(point.parse(coords))
  })

  // Last case: from another point
  let assert [coords, _from, other] = instrs

  From(point.parse(coords), other)
}

fn to_loc_instr(line: String) -> #(String, Instruction) {
  let assert [loc, _is, ..rest] = string.split(line, " ")
  #(loc, parse_instruction(rest))
}

fn resolve(loc_instrs: LocInstr, where: String) -> #(point.Point, LocInstr) {
  let assert Ok(instr) = loc_instrs |> dict.get(where)
  case instr {
    Known(p) -> #(p, loc_instrs)
    Between(a, b) -> {
      let #(pos1, loc_instrs) = resolve(loc_instrs, a)
      let #(pos2, loc_instrs) = resolve(loc_instrs, b)
      let resolved = pos1 |> point.middle(pos2)
      #(resolved, loc_instrs |> dict.insert(where, Known(resolved)))
    }
    From(pos, name) -> {
      let #(origin, loc_instrs) = resolve(loc_instrs, name)
      let resolved = origin |> point.move_by(pos)
      #(resolved, loc_instrs |> dict.insert(where, Known(resolved)))
    }
  }
}

pub fn part_1(content: String) -> String {
  content
  |> string.split("\n")
  |> list.map(to_loc_instr)
  |> dict.from_list
  |> resolve("SHOVEL")
  |> pair.first
  |> point.to_string
}

fn mid_constraints(var: String, a: String, b: String) -> String {
  let assert Ok(res) =
    format.sprintf("(assert (midpoint ~s ~s ~s ~s ~s ~s))", [
      var <> "_x",
      var <> "_y",
      a <> "_x",
      a <> "_y",
      b <> "_x",
      b <> "_y",
    ])
  res
}

fn itos(value: Int) -> String {
  int.to_string(value) <> ".0"
}

fn from_constraints(
  var: String,
  from: String,
  of: point.Point,
) -> List(String) {
  let assert Ok(x_format) = case of.x < 0 {
    True ->
      format.sprintf("(assert (= ~s (- ~s ~s)))", [
        var <> "_x",
        from <> "_x",
        of.x |> int.absolute_value |> itos,
      ])
    False ->
      format.sprintf("(assert (= ~s (+ ~s ~s)))", [
        var <> "_x",
        from <> "_x",
        of.x |> itos,
      ])
  }

  let assert Ok(y_format) = case of.y < 0 {
    True ->
      format.sprintf("(assert (= ~s (- ~s ~s)))", [
        var <> "_y",
        from <> "_y",
        of.y |> int.absolute_value |> itos,
      ])
    False ->
      format.sprintf("(assert (= ~s (+ ~s ~s)))", [
        var <> "_y",
        from <> "_y",
        of.y |> itos,
      ])
  }

  [x_format, y_format]
}

fn decl(name: String) -> String {
  "(declare-const " <> name <> " Real)"
}

fn to_constraints(
  instr: #(String, Instruction),
) -> #(List(String), List(String)) {
  let #(k, v) = instr
  case v {
    Known(pos) -> #(
      [
        decl(k <> "_x"),
        decl(k <> "_y"),
      ],
      [
        "(assert (= " <> k <> "_x " <> pos.x |> itos <> "))",
        "(assert (= " <> k <> "_y " <> pos.y |> itos <> "))",
      ],
    )
    From(pos, pt) -> #(
      [
        decl(k <> "_x"),
        decl(k <> "_y"),
        decl(pt <> "_x"),
        decl(pt <> "_y"),
      ],
      from_constraints(k, pt, pos),
    )
    Between(a, b) -> #(
      [
        decl(k <> "_x"),
        decl(k <> "_y"),
        decl(a <> "_x"),
        decl(a <> "_y"),
        decl(b <> "_x"),
        decl(b <> "_y"),
        "(define-fun midpoint ((ax Real) (ay Real)
                          (bx Real) (by Real)
                          (cx Real) (cy Real)) Bool
      (and (= (* 2 ax) (+ bx cx))
           (= (* 2 ay) (+ by cy))))",
      ],
      [
        mid_constraints(k, b, a),
      ],
    )
  }
}

fn parse_z3output(output: String) -> String {
  let assert [_sat, l1, l2, ..] = output |> string.split("\n")
  let xpos =
    l1
    |> string.split(" ")
    |> list.last
    |> parse.unwrap
    |> string.replace(")", "")
    |> parse.float
    |> float.round
    |> int.to_string
  let ypos =
    l2
    |> string.split(" ")
    |> list.last
    |> parse.unwrap
    |> string.replace(")", "")
    |> parse.float
    |> float.round
    |> int.to_string
  xpos <> "," <> ypos
}

pub fn part_2(content: String) -> String {
  let #(cts, asrts) =
    content
    |> string.split("\n")
    |> list.map(to_loc_instr)
    |> list.fold(#(set.new(), set.new()), fn(acc, v) {
      let #(consts, asserts) = acc
      let #(added_consts, added_asserts) = to_constraints(v)
      #(
        set.union(consts, added_consts |> set.from_list),
        set.union(asserts, added_asserts |> set.from_list),
      )
    })

  let rendered =
    cts
    |> set.to_list
    |> list.append(asrts |> set.to_list)
    |> list.append(["(check-sat)", "(get-value (X_x X_y))"])
    |> string.join("\n")

  let assert Ok(_) = simplifile.write("solve.txt", rendered)

  let assert Ok(out) = shellout.command("z3", ["solve.txt"], ".", [])

  parse_z3output(out)
}
