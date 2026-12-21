//// Doc comment: loader.describe
////
//// Turns a ConfigError into the text for a log line.

import dream_config/loader.{describe, get_required_int}

pub fn port_problem() -> String {
  case get_required_int("PORT") {
    Ok(_) -> "PORT is valid"
    Error(error) -> describe(error)
  }
}
