//// Guide: Getting started, test your code
////
//// Tests load_settings by setting the environment variables it reads.

import dream_config/loader.{NotSet}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{after_each, describe, it}
import envoy.{set, unset}
import snippets/readme_quick_start.{Settings, load_settings}

pub fn tests() -> TestSuite {
  describe("load_settings", [
    after_each(fn() {
      unset("DATABASE_URL")
      unset("PORT")
      unset("DEBUG")
      unset("API_KEY")
      Ok(Nil)
    }),
    it("reads every setting from the environment", fn() {
      // Arrange
      set("DATABASE_URL", "postgres://localhost/test")
      set("PORT", "4000")
      set("DEBUG", "yes")
      set("API_KEY", "test-key")

      // Act
      let settings = load_settings()

      // Assert
      settings
      |> should
      |> be_equal(
        Ok(Settings(
          database_url: "postgres://localhost/test",
          port: 4000,
          debug_mode: True,
          api_key: "test-key",
        )),
      )
      |> or_fail_with("Expected the settings from the environment")
    }),
    it("names the setting that is missing", fn() {
      // Arrange
      set("PORT", "4000")

      // Act
      let settings = load_settings()

      // Assert
      settings
      |> should
      |> be_equal(Error(NotSet("DATABASE_URL")))
      |> or_fail_with("Expected an error that names DATABASE_URL")
    }),
  ])
}
