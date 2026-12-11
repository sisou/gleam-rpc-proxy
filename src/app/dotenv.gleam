//// Minimal `.env` loader (replaces the `dotenv_gleam` package, which pins
//// `gleam_stdlib < 1.0`).

import envoy
import gleam/list
import gleam/string
import simplifile

/// Load `KEY=VALUE` lines from `.env` in the working directory into the
/// environment. Blank lines and `#` comments are skipped. A missing file is
/// ignored.
pub fn load() -> Nil {
  case simplifile.read(".env") {
    Ok(contents) -> load_string(contents)
    Error(_) -> Nil
  }
}

fn load_string(contents: String) -> Nil {
  contents
  |> string.split("\n")
  |> list.each(fn(line) {
    let line = string.trim(line)
    case line, string.split_once(line, "=") {
      "", _ -> Nil
      "#" <> _, _ -> Nil
      _, Ok(#(key, value)) -> envoy.set(string.trim(key), string.trim(value))
      // A bare `KEY` line sets the variable to an empty string
      _, Error(_) -> envoy.set(line, "")
    }
  })
}
