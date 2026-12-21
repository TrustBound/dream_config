//// Doc comment: loader.get
////
//// Reads an optional value as an Option.

import dream_config/loader.{get_optional}
import gleam/option.{type Option}

pub fn api_key() -> Option(String) {
  get_optional("API_KEY")
}
