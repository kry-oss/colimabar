# ColimaBar — working notes

A native macOS menu bar controller for [colima](https://github.com/abiosoft/colima). SwiftUI,
no external dependencies, `LSUIElement` (no Dock icon).

## Layout

- `project.yml` — XcodeGen spec; `ColimaBar.xcodeproj/` is **generated and gitignored**.
  `MARKETING_VERSION` here is the release version.
- `ColimaBar/AppState.swift` — the single `@MainActor` observable the whole UI binds to.
- `ColimaBar/Services/` — `ColimaService` (spawns the `colima` CLI), `UpdateChecker`,
  `DiskAlerter`, `AppLog`.
- `ColimaBar/Views/` — menu bar dropdown plus the Settings window.
- `.github/cask.template.rb` — rendered by CI into `kry-oss/homebrew-tap/Casks/colimabar.rb`.

## Common commands

```bash
make regen       # regenerate the Xcode project from project.yml
make typecheck   # swiftc type-check, no Xcode.app needed
make relaunch    # kill running instance, rebuild Debug, launch
make release     # Release build + zip + sha256, same as CI produces
```

## Releasing

1. Bump `MARKETING_VERSION` in `project.yml`, commit as `Bump to vX.Y.Z`.
2. Push, then push a matching `vX.Y.Z` tag.
3. `.github/workflows/release.yml` builds, publishes the GitHub release, and pushes an updated
   cask to `kry-oss/homebrew-tap` with a token from the kry-oss tap GitHub App (org variable
   `HOMEBREW_TAP_APP_ID`, org secret `HOMEBREW_TAP_APP_PRIVATE_KEY`).

Release-notes bullets come from commit subjects since the previous tag, with `Bump to v*`
commits filtered out — so write commit subjects that read as changelog lines.

## Code signing and notarization

The release job signs with a Developer ID certificate and notarizes through
`notarytool`, but **only when the Apple secrets are present** — without them it falls
back to an ad-hoc signed build. The five secrets are kry-oss **org secrets** with
selected-repository access; a repo only gets them when it ships a signed Mac app:

    APPLE_CERTIFICATE            base64 .p12 containing a Developer ID Application cert
    APPLE_CERTIFICATE_PASSWORD   its export password
    APPLE_API_KEY_BASE64         base64 App Store Connect .p8 key
    APPLE_API_KEY                the key ID
    APPLE_API_ISSUER             the issuer UUID

There is deliberately no Team ID secret — it's parsed out of the identity name
(`Developer ID Application: … (TEAMID)`) after import.

ColimaBar is an `.app` bundle built on `macos-15`, so it uses plain `codesign` +
`notarytool` + `stapler`.

Two things are easy to get wrong if you touch that step:

- The notary ticket staples onto the `.app`, not onto the zip that was submitted — the
  published artifact must be **re-zipped after stapling**, and the cask's sha256 taken
  from that second zip.
- Ad-hoc signing silently disables hardened runtime, which notarization requires. It's
  set in `project.yml` but only actually takes effect on the signed branch.

- Xcode injects the debug-only `com.apple.security.get-task-allow` entitlement unless
  `CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO`, and the notary service rejects builds that
  carry it. The job checks for it before submitting, and prints Apple's notary log when
  a submission is not `Accepted`.

The Gatekeeper caveats in `.github/cask.template.rb` sit between `__GATEKEEPER_BEGIN__` /
`__GATEKEEPER_END__` markers; the workflow keeps them only for an ad-hoc (unsigned) build.
