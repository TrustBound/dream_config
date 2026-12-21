//// Doc comment: loader.get_required_int
////
//// Reads a required integer and uses it.

import dream_config/loader.{type ConfigError, get_required_int}
import gleam/int.{to_string}
import gleam/result.{try}

pub fn listen_address() -> Result(String, ConfigError) {
  use port <- try(get_required_int("PORT"))
  Ok("0.0.0.0:" <> to_string(port))
}
