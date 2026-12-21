//// Keep the original ParseError as the cause of a Dream error.

import dream_config/dotenv.{type ParseError, MissingEquals, parse_error_to_error}
import dream_errors.{type Error}

pub fn get_error() -> Error(ParseError) {
  parse_error_to_error(MissingEquals(2))
}
