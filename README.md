<div align="center">
  <img src="https://raw.githubusercontent.com/TrustBound/dream/main/ricky_and_lucy.png" alt="Ricky Moony and Lucy, a moon shaped mascot for Dream with the star shaped mascot for Gleam, each with cute cartoon eyes and a smile" width="200">

<b>Typed settings for Gleam. Errors that name the variable.</b>

</div>

<br />

<div align="center">
  <a href="https://hex.pm/packages/dream_config"><img src="https://img.shields.io/hexpm/v/dream_config" alt="Hex Package"></a>
  <a href="https://github.com/TrustBound/dream_config/releases"><img src="https://img.shields.io/github/v/release/TrustBound/dream_config?label=Release" alt="Latest Release"></a>
  <a href="https://hexdocs.pm/dream_config"><img src="https://img.shields.io/badge/hex-docs-lightgreen.svg" alt="HexDocs"></a>
  <a href="https://github.com/TrustBound/dream_config/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/TrustBound/dream_config/badges/coverage.json" alt="Coverage"></a>
  <a href="https://github.com/TrustBound/dream_config/blob/main/LICENSE.md"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://gleam.run"><img src="https://img.shields.io/badge/gleam-%E2%9C%A8-ffaff3" alt="Gleam"></a>
</div>

<br />

## What is Dream Config?

Dream Config gets your app's settings right before your app starts. Every setting arrives with the type you asked for, so the rest of your code never has to second-guess it. A missing or wrong setting stops the app on the spot, with a message that names exactly which one to fix. And the values your platform sets always win over local files, so what you deploy is what runs.

## Features

### Read settings with types

Required and optional values, read as the type you need. [Read more](https://github.com/TrustBound/dream_config/blob/main/docs/guides/typed-values.md).

| Feature                               | What you get                                                        |
| ------------------------------------- | ------------------------------------------------------------------- |
| 🔤 **Strings, integers and booleans** | `get`, `get_required`, `get_int`, `get_required_int` and `get_bool` |
| ✳️ **Required or optional**            | A required value that is empty is an error                          |
| 🎚️ **Defaults**                       | A default applies only when the setting is not set                  |

### Errors that name the variable

One typed error for every read. [Read more](https://github.com/TrustBound/dream_config/blob/main/docs/guides/getting-started.md#when-a-setting-is-missing-or-wrong).

| Feature                  | What you get                                                     |
| ------------------------ | ---------------------------------------------------------------- |
| 🏷️ **Typed errors**      | `NotSet`, `NotAnInteger` or `Empty`, each with the variable name |
| 💬 **Readable messages** | `describe` turns an error into a message to print at start-up    |

### .env files

Local values in development, with the platform's values untouched. [Read more](https://github.com/TrustBound/dream_config/blob/main/docs/guides/env-files.md).

| Feature                      | What you get                                                                            |
| ---------------------------- | --------------------------------------------------------------------------------------- |
| 🥇 **The environment wins**  | A variable that is already set keeps its value; the override functions let the file win |
| 📂 **A file from a path**    | Load a secrets file, or a second file, from any path                                    |
| 🧾 **Errors for a bad file** | The path and the line number of the problem                                             |

## A Quick Example

Read your settings into a record. Each error names the variable:

### Read the settings into a record <a href="https://github.com/TrustBound/dream_config/blob/3.0.0/test/snippets/readme_quick_start.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a> <a href="https://github.com/TrustBound/dream_config/blob/3.0.0/docs/guides/getting-started.md#read-the-settings-into-a-record-"><img align="right" alt="Guide: Load your app's settings at startup" title="Guide: Load your app's settings at startup" src="https://img.shields.io/badge/%F0%9F%93%96_read-guide-blue.svg?style=flat-square"></a>

```gleam
import dream_config/loader.{
  type ConfigError, get_bool, get_optional, get_required, get_required_int,
}
import gleam/option.{unwrap}
import gleam/result.{try}

pub type Settings {
  Settings(database_url: String, port: Int, debug_mode: Bool, api_key: String)
}

pub fn load_settings() -> Result(Settings, ConfigError) {
  // Required: the error names the variable that is not set, empty or wrong
  use database_url <- try(get_required("DATABASE_URL"))
  use port <- try(get_required_int("PORT"))

  // Optional, with defaults
  let debug_mode = get_bool("DEBUG")
  let api_key = get_optional("API_KEY") |> unwrap("default-key")

  Ok(Settings(database_url:, port:, debug_mode:, api_key:))
}
```

**Run this:** `load_settings()` with `DATABASE_URL` and `PORT` set → `Ok(Settings(..))`. With `PORT` unset it returns `Error(NotSet("PORT"))`.

## Installation

```sh
gleam add dream_config
```

## Guides

- [Getting started](https://github.com/TrustBound/dream_config/blob/main/docs/guides/getting-started.md): load your app's settings into a typed record at startup, stop with a clear message when one is missing, empty or wrong, and test the loader
- [Use a .env file in development](https://github.com/TrustBound/dream_config/blob/main/docs/guides/env-files.md): which value wins between the environment and the file, the override functions, a secrets file from a path, the file format, and the errors for a bad file
- [Read optional settings, numbers and flags](https://github.com/TrustBound/dream_config/blob/main/docs/guides/typed-values.md): defaults that apply only when a setting is not set, range checks, and the values that `get_bool` accepts
- [API reference](https://hexdocs.pm/dream_config): every module and function on HexDocs

## Requirements

- Gleam 1.19.2 or newer on Erlang/OTP 28 (the versions CI uses). Dream Config reads the environment through Erlang.
- Its only dependency is the Gleam standard library.

## About Dream

[Dream](https://github.com/TrustBound/dream) is a collection of Gleam packages for building production web applications. Each package implements its standards completely, shares the same naming and style as the others, and is fully tested. TrustBound builds Dream for its own production systems and shares it in the hope that it helps yours.

Dream Config works on its own. You don't need the rest of Dream to use it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). The coding and testing standards are Dream's: see [Dream's contributing guide](https://github.com/TrustBound/dream/blob/release/3.0.0/docs/contributing/contributing.md).

## License

MIT — see [LICENSE.md](https://github.com/TrustBound/dream_config/blob/main/LICENSE.md)
