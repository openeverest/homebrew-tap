# Automation Scripts

## update-formula.sh

Writes a formula for a new release, from its template in `templates/`. It creates the formula if it doesn't exist yet.

| Formula | Template | Versions | Binaries |
|---|---|---|---|
| `everestctl` | `templates/everestctl.rb.in` | 1.x only | `everestctl-<os>-<arch>` |
| `openeverest` | `templates/openeverest.rb.in` | 2.x and later | `openeverest-<os>-<arch>`, checked against `openeverest-checksums.txt` |

A version whose major doesn't match the formula is refused.

### Manual Usage

```bash
./scripts/update-formula.sh <formula> <version> [repository]
```

Example:
```bash
./scripts/update-formula.sh everestctl 1.18.1
./scripts/update-formula.sh openeverest 2.0.0
```

`repository` is the GitHub repository whose release holds the binaries, `openeverest/openeverest` by default.

This will:
1. Download the binaries for darwin-amd64, darwin-arm64, linux-amd64 and linux-arm64 from the release `v<version>` of `repository`. Any download error, such as a missing asset, stops the script before it writes anything.
2. Calculate their SHA-256 hashes and, for `openeverest`, check them against the release's `openeverest-checksums.txt`.
3. Write `Formula/<formula>.rb` from the template.

Review the change with `git diff`, then commit only that formula.

### Automated Usage

The Update Formula workflow runs the script and commits the formula it wrote, and nothing else. It refuses pre-release versions unless it is a dry run.

#### 1. Manual Trigger (workflow_dispatch)

Go to Actions → Update Formula → Run workflow, and choose the formula, the version and, if not `openeverest/openeverest`, the repository. Tick *dry run* to see the change without committing it; a dry run also takes a pre-release version, to test a release candidate. From the command line:

```bash
gh workflow run update-formula.yml -R openeverest/homebrew-tap --ref <branch> \
  -f formula=openeverest -f version=2.0.0-rc.1 -f dry_run=true
```

#### 2. Repository Dispatch (from openeverest/openeverest)

OpenEverest's release sends a `new-release` repository dispatch when a final release is published:

```bash
curl -fsSL -X POST \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer <TOKEN>" \
  https://api.github.com/repos/openeverest/homebrew-tap/dispatches \
  -d '{"event_type":"new-release","client_payload":{"version":"2.0.0","formula":"openeverest","repository":"openeverest/openeverest"}}'
```

The `client_payload` fields:

| Field | Required | Default | Meaning |
|---|---|---|---|
| `version` | yes | | The release's version, `X.Y.Z` without the leading `v` |
| `formula` | no | `everestctl` | `everestctl` or `openeverest` |
| `repository` | no | `openeverest/openeverest` | The repository whose release holds the binaries, as `owner/name` |

The OpenEverest 1.x release sends only `version`, so it updates `everestctl`. When the `openeverest` CLI moves to its own repository, its release sends that repository, and the tap needs no change.
