//// Guide: Getting started, step 3
////
//// Loads the .env file and the settings once, then starts the app or stops
//// with the reason.

import dream_config/loader.{describe, format_load_error, load_dotenv}
import gleam/int.{to_string}
import gleam/io.{println, println_error}
import gleam/result.{map_error, try}
import snippets/readme_quick_start.{type Settings, load_settings}

pub fn main() -> Nil {
  case start() {
    Ok(message) -> println(message)
    Error(reason) -> {
      println_error("Cannot start: " <> reason)
      halt(1)
    }
  }
}

pub fn start() -> Result(String, String) {
  // Local values. A variable that is already set keeps its value.
  use _ <- try(load_dotenv() |> map_error(format_load_error))
  use settings <- try(load_settings() |> map_error(describe))
  Ok(serve(settings))
}

fn serve(settings: Settings) -> String {
  "Listening on port " <> to_string(settings.port)
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
