import gleam/int
import gleam/time/duration
import gleam/time/timestamp

pub fn runtime(callback: fn(String) -> Int, input: String) -> String {
  let before = timestamp.system_time()
  let res = callback(input)
  let diff = timestamp.difference(before, timestamp.system_time())
  { res |> int.to_string() } <> "
took: " <> { diff |> duration.to_iso8601_string() } <> "\n-------"
}
