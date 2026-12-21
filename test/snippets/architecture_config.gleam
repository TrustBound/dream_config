//// Architecture reference: dream_config
////
//// Loads the app configuration from the environment and an optional .env
//// file.

import dream_config/loader.{
  type ConfigError, NotSet, describe, format_load_error, get_int, get_required,
  load_dotenv,
}
import gleam/result.{map_error, try}

pub type AppConfig {
  AppConfig(database_url: String, port: Int)
}

pub fn load_config() -> Result(AppConfig, String) {
  use _ <- try(load_dotenv() |> map_error(format_load_error))
  use database_url <- try(get_required("DATABASE_URL") |> map_error(describe))
  use port <- try(get_port() |> map_error(describe))
  Ok(AppConfig(database_url: database_url, port: port))
}

fn get_port() -> Result(Int, ConfigError) {
  case get_int("PORT") {
    Error(NotSet(_)) -> Ok(3000)
    other -> other
  }
}
