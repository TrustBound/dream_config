//// README: Required Values
////
//// Fails when a value the application needs is not set, empty or wrong.

import dream_config/loader.{type ConfigError, get_required, get_required_int}
import gleam/result.{try}

pub type AppConfig {
  AppConfig(database_url: String, port: Int)
}

pub fn load_config() -> Result(AppConfig, ConfigError) {
  use database_url <- try(get_required("DATABASE_URL"))
  use port <- try(get_required_int("PORT"))

  Ok(AppConfig(database_url: database_url, port: port))
}
