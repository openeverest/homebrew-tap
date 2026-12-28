# OpenEverest Homebrew Tap

Homebrew tap for the OpenEverest CLIs:

| Formula | CLI | For |
|---|---|---|
| `everestctl` | `everestctl` | OpenEverest 1.x |
| `openeverest` | `openeverest` | OpenEverest 2 |

The two formulas install different binaries, so both can be installed side by side. Upgrading one never moves you to the other: moving to OpenEverest 2 is always a separate `brew install openeverest/tap/openeverest`.

## Installation

```bash
brew install openeverest/tap/everestctl   # OpenEverest 1.x
brew install openeverest/tap/openeverest  # OpenEverest 2
```

Since Homebrew 6, a formula from a tap outside Homebrew installs only once it is trusted ([Tap Trust](https://docs.brew.sh/Tap-Trust)). Naming it in full, as above, trusts that one formula. `brew upgrade` then works with the short name. To install by short name, trust the formula first, for example `brew trust --formula openeverest/tap/openeverest`.

## OpenEverest 2

`openeverest` manages an OpenEverest 2 installation, but it doesn't install one: OpenEverest 2 is installed with Helm. See the [installation documentation](https://openeverest.io/docs/current/install/install_everest_helm_charts/).

## OpenEverest 1.x

### Install OpenEverest

Install with wizard (interactive):
```bash
everestctl install
```

Install without wizard (headless):
```bash
everestctl install --namespaces <namespace-name> --operator.mongodb=true --operator.postgresql=true --operator.mysql=true --skip-wizard
```

### Common Commands

Add a namespace:
```bash
everestctl namespaces add <NAMESPACE>
```

Skip database namespace during installation:
```bash
everestctl install --skip-db-namespace
```

Update admin password:
```bash
everestctl accounts set-password --username admin
```

### Documentation

For detailed installation and usage instructions, see the [OpenEverest 1.18 documentation](https://openeverest.io/docs/1.18/).

## Maintainers

The formulas are written from the templates in `templates/` by `scripts/update-formula.sh`, which the Update Formula workflow runs when OpenEverest is released. See [scripts/README.md](scripts/README.md).
