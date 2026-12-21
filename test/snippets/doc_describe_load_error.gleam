//// Doc comment: loader.format_load_error
////
//// Turns a LoadError into the text for a log line.

import dream_config/loader.{format_load_error, load_dotenv_from}
import gleam/result.{map_error}

pub fn load_or_explain(path: String) -> Result(Nil, String) {
  load_dotenv_from(path)
  |> map_error(format_load_error)
}
