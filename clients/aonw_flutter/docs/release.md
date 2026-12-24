# macOS release

The native target is macOS 12 or later on Apple Silicon. See the [browser guide](../../../docs/web.md)
for the web bundle. Use the [pinned SDKs](../../../docs/README.md#run-the-game)
and a full Xcode installation.

## Build and test

Run from the repository root. Substitute the next build number for `1`.

Profile and Release both target arm64. Keep the Xcode project and CocoaPods
deployment targets in sync. Flutter prepares the engine framework using
`ARCHS` before Xcode applies `EXCLUDED_ARCHS`.

The macOS runner enables Impeller on Metal in `Runner/Info.plist`. Check the
first launch of both [performance workloads](../../../docs/performance-benchmarks.md)
on fresh installs. With the pinned Flutter SDK, expect
`shaderFiltersSupported` to be true and the full HUD to build a fog mask.
Keep a record of the first launch even when the repeat passes.

```sh
make flutter-client-release-check \
  FLUTTER_CLIENT_API_BASE_URL=https://api.aonw.net \
  FLUTTER_CLIENT_BUILD_NUMBER=1
```

This runs client, device and performance tests, checks the HTTPS origin and
positive build number, builds the app and verifies the resulting bundle.
For the build alone, use `make flutter-client-release-build` with the same
variables. To repeat verification without rebuilding, run

```sh
make flutter-client-release-bundle-check FLUTTER_CLIENT_BUILD_NUMBER=1
```

This loads native code. Run it only on a trusted local build using arm64
Python. The default app is
`clients/aonw_flutter/build/macos/Build/Products/Release/aonw_flutter.app`.
Override `FLUTTER_CLIENT_RELEASE_APP` to check a different build path.
The check verifies the signature, required entitlements, absence of debugger
access, bundle ID, build number, Impeller flag and arm64 binaries. It loads
the packaged engine, checks its API and build identity, opens the bundled
Starter scenario, moves a unit and verifies that a stale command leaves the
snapshot unchanged. An ad hoc signature can pass this local check. Complete
the distribution checklist separately.

The build number also sets `AONW_BUILD_NUMBER`. Before sign-in the client
checks `appStatus.versionStatus`. Verify that the server accepts the build
and that a local session opens with the packaged Rust library.

## Distribution checklist

Signing, packaging and notarization are separate from the Make target.

1. Check the bundle identity, entitlements and native library. Test startup,
   offline play, sign-in and Keychain storage on an installed copy.
2. Use a Developer ID Application signature for direct distribution.
   Verify the signature, notarize the application and staple the ticket.
   Keep signing material outside Git. Never publish an ad-hoc build.
3. Verify the downloadable ZIP, record its SHA-256, source commit, API origin,
   build number, signing identity, notarization and test results. Publish
   release notes with the artifact. Never reuse an existing build number.

## Rollback

Keep the previous signed and notarized package. Restore its download and
release metadata and make sure the server accepts that build. Check
[database and protocol compatibility](../../../docs/build-and-deploy.md#database-changes-and-recovery)
before rolling back the server.
