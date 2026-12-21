//// Guide: Read optional settings, numbers and flags, step 1
////
//// Uses a default only when PORT is not set. Every other error stops.

import dream_config/loader.{type ConfigError, NotSet, get_int}

pub fn port() -> Result(Int, ConfigError) {
  case get_int("PORT") {
    Error(NotSet(_)) -> Ok(3000)
    other -> other
  }
}
