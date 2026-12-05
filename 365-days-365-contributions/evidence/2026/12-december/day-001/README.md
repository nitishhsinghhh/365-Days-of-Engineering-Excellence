# Evidence — Day 001 (2026-12-05)

## Summary

Supporting artifacts for PR #15251 (`fix/api-host-gateway-go127`, commit `170ccbfe762dc9398f59211bdf427e0b9dab7518`) and local integration verification on Apple Silicon macOS (`Colima` + `Docker`).

## Artifacts Index

- **Screenshots:** Environment setup/verification and PR #15251 checks and reviews (`nitishhsinghhh:fix/api-host-gateway-go127` -> `cli:trunk`).
- **Test output:** `api_host` black-box gateway suite (`./script/api-host-gateway/run.sh`) across Phases 1, 2, and 3 (`all assertions passed`, including `93` paginated labels and `auth_header:true` gateway log entries).
- **Build logs:**
  - Failure log with `golang:1.26` (`go 1.26.11`, `GOTOOLCHAIN=local`): `go: go.mod requires go >= 1.27.0` and `error: building gh`.
  - Success log with `golang:1.27` override and updated `script/api-host-gateway/run.sh` default (`a2e5290fb` / `a2e5290fb-dirty`).
- **Technical diagrams:** Host macOS (`Colima` Docker daemon) -> container (`golang:1.27`, `/src:ro`, port `443`, `SSL_CERT_FILE`) -> `gh-gateway.internal` / `api.github.com` routing flow.

### Screenshots

#### Setup Verification & PR #15251 Checks

- **Setup & verification run:** Installed/started `colima` and `docker` (`brew install colima docker`) and ran the `api_host` black-box gateway suite (`GH_APIHOST_ALLOW_DIRTY=yes ./script/api-host-gateway/run.sh`).

![PR #15251 setup verification](../../../../../docs/screenshots/pr-15251-setup_verification.png)

![PR #15251 checks and reviews](../../../../../docs/screenshots/pr-15251-checks-and-reviews.png)

- **PR #15251 checks & reviews:** Shows PR #15251 status, Copilot review note, pending `cli/code-reviewers` review, and workflow approval status.

## Security & Hygiene Rules

- Never store credentials, access tokens (`GH_TOKEN`, `GH_APIHOST_ORG_TOKEN`, fine-grained PATs), session cookies, or private customer data.
- Redact or exclude local paths, hostnames, or account identifiers if sharing artifacts outside a private workspace.