# Advent of code 2026


```sh
gleam run -m prepare # Download the file for the current day
gleam run -m prepare -- --day 10 --year 2025 # Download the file for the 10th day of 2025
gleam run -m day10 # Run the tests for day 10
gleam test  # Test all the days
```


## Conclusion

Was fun learning gleam along the way.

Really loved the fully typed langage, as opposed to elixir. The small but extensive standard library is really nice. Didn't really need anything more.
Was nice having working libraries to handle http client, calling shell commands (for z3) and handle files.
Really tried but failed to solve day 10 part 2 using a fully functional method, which was frustrating, I might not be enough used to programming in a 100% functional way enough to overcome this one.

Function piping is really nice, and piping several methods always feels nice. Coming from elm, not too lost.
The `use` keyword took me a bit to understand, but I started to see its potential at the end of the aoc.

I sometimes missed features from other ff languages like curying, but it was not a deal-breaker.
Could be interesting to try and use only purely function languages for future years ...