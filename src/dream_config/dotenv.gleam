//// Parser for the text of a `.env` file.
////
//// Read variables without changing the process environment. To set them, use `dream_config/loader`.
////
//// The format is the one that the `dot_env` package reads:
////
//// - Each variable is `NAME=VALUE` on its own line. An `export ` before the
////   name is allowed and has no effect. The name is trimmed and changed to
////   upper case.
//// - A value with no quote ends at the end of the line or at a `#`, and is
////   trimmed.
//// - A value in double quotes (`"`), single quotes (`'`) or backticks (`` ` ``)
////   can hold `#` and line breaks. A backslash before the quote character
////   puts that character in the value. In double quotes, `\n` is a line
////   break. After the closing quote, only spaces and a comment can follow on
////   the same line.
//// - A line that starts with `#` is a comment. Empty lines are skipped.
//// - Windows line endings (`\r\n`) are read as `\n`.
//// - One byte order mark (U+FEFF) at the start of the text is skipped.

import dream_errors.{Invalid}
import gleam/int.{to_string}
import gleam/list.{reverse}
import gleam/result.{try}
import gleam/string.{concat, replace, to_graphemes, trim, uppercase}

/// One variable from a `.env` file.
pub type Variable {
  /// A name and its decoded value in the order they appeared in the file.
  Variable(name: String, value: String)
}

/// Why the text is not a valid `.env` file.
///
/// `line` is the line number (from 1) where the problem is. For a quote that
/// is not closed, it is the line of the opening quote.
pub type ParseError {
  /// A line has no `=` after the name.
  MissingEquals(line: Int)
  /// The name before the `=` is empty.
  EmptyName(line: Int)
  /// A quoted value has no closing quote.
  QuoteNotClosed(line: Int, quote: Quote)
  /// Text other than spaces or a comment follows a closing quote.
  TextAfterClosingQuote(line: Int, quote: Quote)
}

/// The kind of quote around a value.
pub type Quote {
  /// A double-quoted value allows an escaped newline.
  DoubleQuote
  /// A single-quoted value keeps a literal backslash before n.
  SingleQuote
  /// A value between backticks can contain both kinds of quotation mark.
  Backtick
}

/// Parse the text of a `.env` file into its variables, in file order.
///
/// Returns `Error(ParseError)` for the first line that is not valid: a line
/// with no `=`, an empty name, a quote that is not closed, or text after a
/// closing quote.
///
/// ## Example
///
/// ### Read a variable <a href="https://github.com/TrustBound/dream_config/blob/3.0.0/test/snippets/doc_parse.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_config/dotenv.{type ParseError, type Variable, parse}
///
/// pub fn get_settings() -> Result(List(Variable), ParseError) {
///   parse("PORT=8080")
/// }
/// ```
pub fn parse(text: String) -> Result(List(Variable), ParseError) {
  text
  |> remove_byte_order_mark
  |> replace("\r\n", "\n")
  |> to_graphemes
  |> parse_lines(1, [])
}

/// Keep the original ParseError as the cause of a Dream error.
///
/// ## Example
///
/// ### Keep the original ParseError as the cause of a Dream error <a href="https://github.com/TrustBound/dream_config/blob/3.0.0/test/snippets/doc_parse_error_to_error.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_config/dotenv.{type ParseError, MissingEquals, parse_error_to_error}
/// import dream_errors.{type Error}
///
/// pub fn get_error() -> Error(ParseError) {
///   parse_error_to_error(MissingEquals(2))
/// }
/// ```
pub fn parse_error_to_error(
  error: ParseError,
) -> dream_errors.Error(ParseError) {
  Invalid("Invalid .env entry on line " <> to_string(error.line), error)
}

fn remove_byte_order_mark(text: String) -> String {
  case text {
    "\u{FEFF}" <> rest -> rest
    _ -> text
  }
}

fn parse_lines(
  characters: List(String),
  line: Int,
  variables: List(Variable),
) -> Result(List(Variable), ParseError) {
  case characters {
    [] -> Ok(reverse(variables))
    ["\n", ..rest] -> parse_lines(rest, line + 1, variables)
    [" ", ..rest] | ["\t", ..rest] -> parse_lines(rest, line, variables)
    ["#", ..rest] -> parse_lines(remove_comment(rest), line, variables)
    ["e", "x", "p", "o", "r", "t", " ", ..rest] ->
      parse_lines(rest, line, variables)
    _ -> parse_variable(characters, line, variables)
  }
}

fn parse_variable(
  characters: List(String),
  line: Int,
  variables: List(Variable),
) -> Result(List(Variable), ParseError) {
  use #(name, after_name) <- try(parse_name(characters, line, []))
  use #(value, rest, next_line) <- try(parse_value(after_name, line))
  let variable = Variable(name: uppercase(name), value: value)
  parse_lines(rest, next_line, [variable, ..variables])
}

fn parse_name(
  characters: List(String),
  line: Int,
  name: List(String),
) -> Result(#(String, List(String)), ParseError) {
  case characters {
    ["=", ..rest] -> validate_name(join(name) |> trim, rest, line)
    [] | ["\n", ..] -> Error(MissingEquals(line))
    [character, ..rest] -> parse_name(rest, line, [character, ..name])
  }
}

fn validate_name(
  name: String,
  rest: List(String),
  line: Int,
) -> Result(#(String, List(String)), ParseError) {
  case name {
    "" -> Error(EmptyName(line))
    _ -> Ok(#(name, rest))
  }
}

/// Returns the value, the characters after it (from the end of its line) and
/// the line number of that end of line.
fn parse_value(
  characters: List(String),
  line: Int,
) -> Result(#(String, List(String), Int), ParseError) {
  case characters {
    ["\"", ..rest] -> parse_quoted(rest, DoubleQuote, line, line, [])
    ["'", ..rest] -> parse_quoted(rest, SingleQuote, line, line, [])
    ["`", ..rest] -> parse_quoted(rest, Backtick, line, line, [])
    _ -> Ok(parse_unquoted(characters, line, []))
  }
}

fn parse_unquoted(
  characters: List(String),
  line: Int,
  value: List(String),
) -> #(String, List(String), Int) {
  case characters {
    [] | ["\n", ..] -> #(join(value) |> trim, characters, line)
    ["#", ..rest] -> #(join(value) |> trim, remove_comment(rest), line)
    [character, ..rest] -> parse_unquoted(rest, line, [character, ..value])
  }
}

fn parse_quoted(
  characters: List(String),
  quote: Quote,
  opening_line: Int,
  line: Int,
  value: List(String),
) -> Result(#(String, List(String), Int), ParseError) {
  case characters, get_quote_character(quote) {
    [], _ -> Error(QuoteNotClosed(opening_line, quote))
    ["\\", character, ..rest], mark if character == mark ->
      parse_quoted(rest, quote, opening_line, line, [character, ..value])
    ["\\", "n", ..rest], "\"" ->
      parse_quoted(rest, quote, opening_line, line, ["\n", ..value])
    ["\n", ..rest], _ ->
      parse_quoted(rest, quote, opening_line, line + 1, ["\n", ..value])
    [character, ..rest], mark if character == mark ->
      parse_quoted_end(rest, quote, line, join(value))
    [character, ..rest], _ ->
      parse_quoted(rest, quote, opening_line, line, [character, ..value])
  }
}

fn parse_quoted_end(
  characters: List(String),
  quote: Quote,
  line: Int,
  value: String,
) -> Result(#(String, List(String), Int), ParseError) {
  use rest <- try(skip_to_line_end(characters, quote, line))
  Ok(#(value, rest, line))
}

fn skip_to_line_end(
  characters: List(String),
  quote: Quote,
  line: Int,
) -> Result(List(String), ParseError) {
  case characters {
    [] | ["\n", ..] -> Ok(characters)
    [" ", ..rest] | ["\t", ..rest] -> skip_to_line_end(rest, quote, line)
    ["#", ..rest] -> Ok(remove_comment(rest))
    _ -> Error(TextAfterClosingQuote(line, quote))
  }
}

fn get_quote_character(quote: Quote) -> String {
  case quote {
    DoubleQuote -> "\""
    SingleQuote -> "'"
    Backtick -> "`"
  }
}

/// Returns the characters from the end of the comment's line.
fn remove_comment(characters: List(String)) -> List(String) {
  case characters {
    [] | ["\n", ..] -> characters
    [_, ..rest] -> remove_comment(rest)
  }
}

fn join(reversed_characters: List(String)) -> String {
  reversed_characters |> reverse |> concat
}
