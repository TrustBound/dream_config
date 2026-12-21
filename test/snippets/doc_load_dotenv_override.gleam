//// Doc comment: loader.load_dotenv_override
////
//// Loads the .env file over the variables that are set, then reads a value.

import dream_config/loader.{
  describe, format_load_error, get_required, load_dotenv_override,
}
import gleam/result.{map_error, try}

pub fn database_url_from_file() -> Result(String, String) {
  // The value in the .env file replaces a variable that is already set
  use _ <- try(
    load_dotenv_override()
    |> map_error(format_load_error),
  )
  get_required("DATABASE_URL") |> map_error(describe)
}
