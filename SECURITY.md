# Security Policy

## Reporting a vulnerability

Please do not open a public issue for security problems. Report them privately through
GitHub's [private vulnerability reporting](https://github.com/kry-oss/colimabar/security/advisories/new)
for this repository. Include the affected version, steps to reproduce and the impact you
expect. We aim to acknowledge reports within five working days.

## Supported versions

Only the latest release receives fixes.

## Scope notes

ColimaBar runs the local `colima` and `docker` CLIs on your behalf and talks to GitHub's
public releases API for update checks. It stores only its own preferences in `UserDefaults`
and sends no credentials anywhere.
