//// Tests for the config snippet in Dream's deployment guide
//// (docs/guides/deployment.md in the dream repository).
////
//// Each test sets the environment variables it needs. `after_each` unsets
//// them.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, describe, it}
import envoy.{set, unset}
import snippets/deployment_guide_config.{Config, load}

pub fn tests() -> TestSuite {
  describe("deployment_guide_config.load", [
    after_each(fn() {
      unset("DATABASE_URL")
      unset("SECRET_KEY")
      unset("PORT")
      Ok(Nil)
    }),
    it("returns the config when every variable is set", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      set("SECRET_KEY", "example-secret-key")
      set("PORT", "8080")

      // Act
      let result = load()

      // Assert
      result
      |> should
      |> be_equal(
        Ok(Config(
          database_url: "postgres://localhost/app",
          port: 8080,
          secret_key: "example-secret-key",
        )),
      )
      |> or_fail_with("load should read every value")
    }),
    it("uses port 3000 when PORT is not set", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      set("SECRET_KEY", "example-secret-key")
      unset("PORT")

      // Act
      let result = load()

      // Assert
      result
      |> should
      |> be_equal(
        Ok(Config(
          database_url: "postgres://localhost/app",
          port: 3000,
          secret_key: "example-secret-key",
        )),
      )
      |> or_fail_with("load should use port 3000")
    }),
    it("returns an error when PORT is not a number", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      set("SECRET_KEY", "example-secret-key")
      set("PORT", "eighty")

      // Act
      let result = load()

      // Assert
      result
      |> should
      |> be_equal(Error("PORT must be a number, got: eighty"))
      |> or_fail_with("load should reject PORT=eighty")
    }),
    it("returns an error when DATABASE_URL is not set", fn() {
      // Arrange
      unset("DATABASE_URL")
      set("SECRET_KEY", "example-secret-key")
      set("PORT", "8080")

      // Act
      let result = load()

      // Assert
      result
      |> should
      |> be_equal(Error("DATABASE_URL not set"))
      |> or_fail_with("load should name DATABASE_URL")
    }),
    it("returns an error when SECRET_KEY is not set", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/app")
      unset("SECRET_KEY")
      set("PORT", "8080")

      // Act
      let result = load()

      // Assert
      result
      |> should
      |> be_equal(Error("SECRET_KEY not set"))
      |> or_fail_with("load should name SECRET_KEY")
    }),
  ])
}
