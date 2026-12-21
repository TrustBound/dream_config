//// Doc comment: loader.load_dotenv
////
//// Loads the .env file, then reads a required value.

import dream_config/loader.{
  describe, format_load_error, get_required, load_dotenv,
}
import gleam/result.{map_error, try}

pub fn database_url_at_startup() -> Result(String, String) {
  // A missing .env file is not an error, a malformed one is
  use _ <- try(load_dotenv() |> map_error(format_load_error))
  get_required("DATABASE_URL") |> map_error(describe)
}
