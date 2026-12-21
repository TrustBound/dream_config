//// Tests for the dream_config snippet in Dream's architecture reference
//// (docs/reference/architecture.md in the dream repository).
////
//// Each test sets the environment variables it needs. `after_each` unsets
//// them.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, describe, it}
import envoy.{set, unset}
import snippets/architecture_config.{AppConfig, load_config}

pub fn tests() -> TestSuite {
  describe("architecture_config.load_config", [
    after_each(fn() {
      unset("DATABASE_URL")
      unset("PORT")
      Ok(Nil)
    }),
    it("reads DATABASE_URL and PORT", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      set("PORT", "8080")

      // Act
      let result = load_config()

      // Assert
      result
      |> should
      |> be_equal(
        Ok(AppConfig(database_url: "postgres://localhost/app", port: 8080)),
      )
      |> or_fail_with("load_config should read both values")
    }),
    it("reports a malformed port instead of falling back to 3000", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      set("PORT", "eighty")

      // Act
      let result = load_config()

      // Assert
      result
      |> should
      |> be_equal(Error("Environment variable PORT must be an integer"))
      |> or_fail_with("The error should name PORT")
    }),
    it("uses port 3000 when PORT is not set", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      unset("PORT")

      // Act
      let result = load_config()

      // Assert
      result
      |> should
      |> be_equal(
        Ok(AppConfig(database_url: "postgres://localhost/app", port: 3000)),
      )
      |> or_fail_with("load_config should use port 3000")
    }),
    it("returns an error when DATABASE_URL is not set", fn() {
      // Arrange
      unset("DATABASE_URL")

      // Act
      let result = load_config()

      // Assert
      result
      |> should
      |> be_equal(Error("Required environment variable not set: DATABASE_URL"))
      |> or_fail_with("load_config should name DATABASE_URL")
    }),
  ])
}
