# Troubleshooting — hailo-ollama won't start / "Address already in use"

## Symptom
Running `hailo-ollama --help` (or `hailo-ollama` a second time) prints an error
instead of help text:

    E [... ConnectionProvider::instantiateServer()]: Error. Couldn't bind.
    Address already in use
    terminate called after throwing an instance of 'std::runtime_error'
    Aborted

## Diagnosis
`hailo-ollama` has no `--help` subcommand — running the binary *is* how you start
the server (it listens on port 8000). "Address already in use" means a
hailo-ollama server is already running and holding port 8000, so a second
instance can't bind to it.

## Fix
The server is already running and holding port 8000 — the error only means a
second instance was launched. Use the running server instead of starting it
again:

    curl -s http://localhost:8000/api/tags | jq

If you genuinely need to stop it, find its PID and kill it:

    pgrep -a hailo-ollama        # e.g. "147280 hailo-ollama"
    kill 147280                  # use your own PID

## Verification
A single running server responds without error:

    curl -s http://localhost:8000/api/tags | jq
    # returns the list of installed models

## See also
- docs/09-run-llms-hailo-ollama.md