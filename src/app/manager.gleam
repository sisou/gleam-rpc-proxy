/// The manager is a background process that runs periodic tasks.
///
/// It's designed as a linked process that runs indefinitely.
///
import gleam/erlang/process

import app/cache.{type Cache}

// One minute
const sleep_milliseconds = 60_000

/// Start the manager. Spawns a linked process that will run indefinitely.
pub fn start(ratelimit_cache: Cache) {
  process.spawn(fn() { run(ratelimit_cache) })
}

/// Vacuum the ratelimit cache periodically.
fn run(ratelimit_cache: Cache) {
  // Wait first
  process.sleep(sleep_milliseconds)

  ratelimit_cache |> cache.vacuum()

  // Recursively call itself
  // Tail calls are optimised automatically in Gleam, so we don't need to worry
  // about stack overflows.
  run(ratelimit_cache)
}
