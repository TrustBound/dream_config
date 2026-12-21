//// Keep the original LoadError as the cause of a Dream error.

import dream_config/loader.{type LoadError, FileNotFound, load_error_to_error}
import dream_errors.{type Error}

pub fn get_error() -> Error(LoadError) {
  load_error_to_error(FileNotFound(".env"))
}
