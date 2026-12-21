//// Read a setting without treating an empty string as missing.

import dream_config/loader.{get_optional}
import gleam/option.{type Option}

pub fn get_key() -> Option(String) {
  get_optional("API_KEY")
}
