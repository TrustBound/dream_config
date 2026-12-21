# dream_config 3.0.0 Release Notes

**Release Date:** Not released yet

## Key Highlights

Read a configuration file before changing the environment. Keep the variable name, file path and line number when a caller handles errors from several Dream packages.

## What's New

- `dream_config/dotenv.parse` reads input supplied by an application, including text from a secrets service. It returns variables in file order without writing them to the process environment.
- `loader.get_optional` distinguishes a missing variable from an empty one.
- `loader.config_error_to_error`, `loader.load_error_to_error` and `dotenv.parse_error_to_error` convert errors to Dream Errors 2. Each keeps the typed cause. Missing settings and files become `NotFound`, unreadable files become `Unavailable`, and malformed input becomes `Invalid`.

## Removed

`loader.describe_load_error` is now `loader.format_load_error`.

## Testing

All 227 tests passed on Apple silicon running macOS 27.2.1 with Erlang/OTP 29 and Gleam 1.19.2. The tests covered all 147 executable source lines. The checker verified 37 Gleam examples.

## Upgrading

### Migration Guide

1. Set the dependency range to `>= 3.0.0 and < 4.0.0` when the release is available.
2. Replace imports and calls of `describe_load_error` with `format_load_error`. The argument, result and messages are unchanged.
3. Keep existing matches on `ConfigError` and `LoadError`. At a boundary that needs the shared error type, use the matching conversion with `result.map_error`. Log the message only. The typed cause can hold the original setting value.

Environment values still win by default. The override functions still give the file priority. A malformed file still leaves every environment value untouched.

## Documentation

See [file precedence](../docs/guides/env-files.md) and [typed values](../docs/guides/typed-values.md).

## Community

[Report a problem](https://github.com/TrustBound/dream_config/issues) with a minimal example and remove any secrets first.
