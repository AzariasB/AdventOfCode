import gleam/float
import gleam/int
import gleam/string

pub fn int(str: String) -> Int {
  let assert Ok(n) = int.parse(str) as { "Invalid int:" <> str }
  n
}

pub fn float(str: String) -> Float {
  let assert Ok(n) = float.parse(str) as { "Invalid float:_" <> str }
  n
}

pub fn index_of(haystack: String, needle: String) -> Result(Int, Nil) {
  case string.split_once(haystack, needle) {
    Ok(#(before, _after)) -> Ok(string.length(before))
    Error(_) -> Error(Nil)
  }
}

pub fn rindex_of(haystack: String, needle: String) -> Result(Int, Nil) {
  case string.split_once(string.reverse(haystack), needle) {
    Ok(#(_before, after)) -> Ok(string.length(after))
    Error(_) -> Error(Nil)
  }
}

pub fn unwrap(res: Result(a, e)) -> a {
  case res {
    Ok(v) -> v
    Error(err) -> panic as { err |> string.inspect }
  }
}
