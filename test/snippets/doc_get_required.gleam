//// Doc comment: loader.get_required
////
//// Reads a value that the application cannot start without.

import dream_config/loader.{describe, get_required}

pub fn database_url() -> Result(String, String) {
  case get_required("DATABASE_URL") {
    Ok(url) -> Ok(url)
    Error(error) -> Error("Cannot start the application: " <> describe(error))
  }
}
