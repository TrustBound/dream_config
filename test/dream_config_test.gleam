//// Runs every test of dream_config with coverage.
////
//// The tests set and unset environment variables of the whole BEAM and write
//// `.env` files, so they run one at a time.

import architecture_snippets_test
import deployment_guide_snippets_test
import doc_snippets_test
import dream_config/dotenv_test
import dream_config/loader_test
import dream_config/mapping_test
import dream_test/coverage.{json_path, minimum_percent, show_missing}
import dream_test/reporters/bdd
import dream_test/reporters/progress
import dream_test/runner.{
  exit_on_failure, max_concurrency, progress_reporter, results_reporters, run,
}
import guide_env_files_test
import guide_getting_started_test
import guide_typed_values_test
import readme_snippets_test
import release_notes_snippets_test
import snippets/guide_env_files_testing
import snippets/guide_getting_started_testing
import snippets/guide_typed_values_testing

pub fn main() {
  runner.new([
    loader_test.tests(),
    mapping_test.tests(),
    dotenv_test.tests(),
    readme_snippets_test.tests(),
    doc_snippets_test.tests(),
    release_notes_snippets_test.tests(),
    architecture_snippets_test.tests(),
    deployment_guide_snippets_test.tests(),
    guide_getting_started_test.tests(),
    guide_getting_started_testing.tests(),
    guide_env_files_test.tests(),
    guide_env_files_testing.tests(),
    guide_typed_values_test.tests(),
    guide_typed_values_testing.tests(),
  ])
  |> max_concurrency(1)
  |> progress_reporter(progress.new())
  |> results_reporters([bdd.new()])
  |> runner.coverage(
    coverage.new()
    |> show_missing()
    |> minimum_percent(100.0)
    |> json_path("build/coverage/coverage.json"),
  )
  |> exit_on_failure()
  |> run()
}
