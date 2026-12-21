# Dart engine client

Flutter uses this package to run a local game. Create a session with
`createAonwEngineSession()` and send typed requests through
`AonwEngineSession.send`. Keep one session per game.

The client checks API version and build identity before play. It decodes
the player's view, events and command results into typed models. Raw JSON
and native pointers stay inside the adapter. Handle a rejected command
using its `AonwCommandRejectionCode`.

## Native

Calls run on a helper isolate. The [build hook](hook/build.dart) compiles
the Rust library with Cargo when the consuming package enables the engine
in `pubspec.yaml`. Flutter already sets this option.

```yaml
hooks:
  user_defines:
    aonw_engine_client:
      engine_backend: true
```

An enabled build requires the target OS and architecture to match the host.
Omitting the setting builds a stub that reports the engine as unavailable.
Run `make engine-client-test` from the repository root for Dart protocol and
native Flutter tests.

## Browser

Each session starts one worker with its own `aonw_engine.wasm` instance.
Availability starts false until the first successful handshake. Requests
and responses cross the worker boundary as UTF-8 JSON. A worker failure
invalidates all pending requests for that session.

See the [browser guide](../../docs/web.md) for builds, storage and `make test-web`.
