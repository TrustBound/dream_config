//// README: Quick Start
////
//// Reads the required and the optional settings into one record.

import dream_config/loader.{
  type ConfigError, get_bool, get_optional, get_required, get_required_int,
}
import gleam/option.{unwrap}
import gleam/result.{try}

pub type Settings {
  Settings(database_url: String, port: Int, debug_mode: Bool, api_key: String)
}

pub fn load_settings() -> Result(Settings, ConfigError) {
  // Required: the error names the variable that is not set, empty or wrong
  use database_url <- try(get_required("DATABASE_URL"))
  use port <- try(get_required_int("PORT"))

  // Optional, with defaults
  let debug_mode = get_bool("DEBUG")
  let api_key = get_optional("API_KEY") |> unwrap("default-key")

  Ok(Settings(database_url:, port:, debug_mode:, api_key:))
}
