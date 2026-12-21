//// Doc comment: loader.load_dotenv_from
////
//// Loads a .env file from a given path.

import dream_config/loader.{type LoadError, load_dotenv_from}

pub fn load_settings_file(path: String) -> Result(Nil, LoadError) {
  // For example "/etc/myapp/.env". A missing file is an error.
  load_dotenv_from(path)
}
