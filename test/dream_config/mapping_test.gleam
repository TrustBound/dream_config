//// The shared category and its original cause are both part of the API.

import dream_config/dotenv.{MissingEquals, Variable}
import dream_config/loader.{
  Empty, FileNotFound, FileNotReadable, FileNotUtf8, NotSet,
  config_error_to_error, format_load_error, load_error_to_error,
}
import dream_errors.{Invalid, NotFound, Unavailable, get_cause}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import envoy.{unset}
import gleam/option.{None}
import snippets/doc_config_error_to_error
import snippets/doc_get_optional.{get_key}
import snippets/doc_load_error_to_error
import snippets/doc_parse.{get_settings}
import snippets/doc_parse_error_to_error

pub fn tests() -> TestSuite {
  describe("shared errors", [
    it("keeps a missing key", fn() {
      // Act
      let actual = doc_config_error_to_error.get_error()

      // Assert
      actual
      |> should
      |> be_equal(NotFound(
        "Required environment variable not set: PORT",
        NotSet("PORT"),
      ))
      |> or_fail_with("keeps a missing key")
    }),
    it("keeps a missing file", fn() {
      // Act
      let actual = doc_load_error_to_error.get_error() |> get_cause

      // Assert
      actual
      |> should
      |> be_equal(FileNotFound(".env"))
      |> or_fail_with("keeps a missing file")
    }),
    it("keeps a line number", fn() {
      // Act
      let actual = doc_parse_error_to_error.get_error()

      // Assert
      actual
      |> should
      |> be_equal(Invalid("Invalid .env entry on line 2", MissingEquals(2)))
      |> or_fail_with("keeps a line number")
    }),
    it("reports the original OS error", fn() {
      // Arrange
      let cause = FileNotReadable("x", "denied")

      // Act
      let actual = load_error_to_error(cause)

      // Assert
      actual
      |> should
      |> be_equal(Unavailable("Cannot load .env file at x: denied", cause))
      |> or_fail_with("reports the original OS error")
    }),
    it("rejects invalid text", fn() {
      // Arrange
      let cause = FileNotUtf8("x")

      // Act
      let actual = load_error_to_error(cause)

      // Assert
      actual
      |> should
      |> be_equal(Invalid(format_load_error(cause), cause))
      |> or_fail_with("rejects invalid text")
    }),
    it("rejects an empty required setting", fn() {
      // Arrange
      let cause = Empty("X")

      // Act
      let actual = config_error_to_error(cause)

      // Assert
      actual
      |> should
      |> be_equal(Invalid(loader.describe(cause), cause))
      |> or_fail_with("rejects an empty required setting")
    }),
    it("parses settings without changing the environment", fn() {
      // Act
      let actual = get_settings()

      // Assert
      actual
      |> should
      |> be_equal(Ok([Variable("PORT", "8080")]))
      |> or_fail_with("parses settings without changing the environment")
    }),
    it("returns None for a missing key", fn() {
      // Arrange
      unset("API_KEY")

      // Act
      let actual = get_key()

      // Assert
      actual
      |> should
      |> be_equal(None)
      |> or_fail_with("returns None for a missing key")
    }),
  ])
}
