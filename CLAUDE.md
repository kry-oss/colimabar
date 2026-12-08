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
