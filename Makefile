# dream_config Makefile

.PHONY: test build format check check-snippets check-standards docs clean

# Run the tests with coverage (fails below 100%)
test:
	@gleam test

# Build the package
build:
	@gleam build --warnings-as-errors

# Format the code
format:
	@gleam format src test dev

# Run every check that CI runs (scripts/check.sh)
check:
	@sh scripts/check.sh
	@$(MAKE) check-standards

check-standards:
	@gleam run -m our_standards -- check --all --exceptions $(if $(BASE),--base=$(BASE))

# Check that each code block in the docs matches a tested snippet
check-snippets:
	@gleam run -m dream_snippets

# Generate the documentation
docs:
	@gleam docs build

# Remove build artifacts
clean:
	@gleam clean
	@rm -f erl_crash.dump
