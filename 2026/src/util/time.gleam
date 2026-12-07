import gleam/string
import gleam/time/duration
import gleam/time/timestamp

pub fn runtime(callback: fn(String) -> a, input: String) -> String {
  let before = timestamp.system_time()
  let res = callback(input)
  let diff = timestamp.difference(before, timestamp.system_time())
  { res |> string.inspect } <> "
took: " <> { diff |> duration.to_iso8601_string() } <> "\n-------"
}
