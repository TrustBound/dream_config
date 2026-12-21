//// Guide: Read optional settings, numbers and flags, step 4
////
//// Reads a required number and checks that it is in a range.

import dream_config/loader.{describe, get_required_int}
import gleam/int.{to_string}
import gleam/result.{map_error, try}

pub fn pool_size() -> Result(Int, String) {
  use size <- try(get_required_int("POOL_SIZE") |> map_error(describe))
  validate_pool_size(size)
}

fn validate_pool_size(size: Int) -> Result(Int, String) {
  case size {
    n if n < 1 || n > 100 ->
      Error("POOL_SIZE must be from 1 to 100, got " <> to_string(n))
    n -> Ok(n)
  }
}
