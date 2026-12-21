//// Read a variable without setting it.

import dream_config/dotenv.{type ParseError, type Variable, parse}

pub fn get_settings() -> Result(List(Variable), ParseError) {
  parse("PORT=8080")
}
