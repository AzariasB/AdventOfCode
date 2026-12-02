import gleam/int
import gleam/string

pub fn int(str: String) -> Int {
  let assert Ok(n) = int.parse(str) as { "Invalid int:" <> str }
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
