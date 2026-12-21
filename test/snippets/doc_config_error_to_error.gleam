//// Keep the original ConfigError as the cause of a Dream error.

import dream_config/loader.{type ConfigError, NotSet, config_error_to_error}
import dream_errors.{type Error}

pub fn get_error() -> Error(ConfigError) {
  config_error_to_error(NotSet("PORT"))
}
