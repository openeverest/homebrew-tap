#!/usr/bin/env bash
#
# Writes Formula/<formula>.rb for a release of an OpenEverest CLI, from
# templates/<formula>.rb.in, with the release's version, URLs and the
# SHA-256 of each binary. It creates the formula if it doesn't exist yet.
#
# Usage:   ./scripts/update-formula.sh <formula> <version> [repository]
# Example: ./scripts/update-formula.sh everestctl 1.18.1
#          ./scripts/update-formula.sh openeverest 2.0.0
#
#   formula     everestctl, the OpenEverest 1.x CLI, which takes only 1.x
#               versions; or openeverest, the OpenEverest 2 CLI, which takes
#               only 2.x and later
#   version     the release's version, without the leading v
#   repository  the GitHub repository whose release holds the binaries, as
#               owner/name; default openeverest/openeverest
#
# It downloads every binary before writing anything, so a missing asset or
# any other HTTP error leaves the formula as it was. For openeverest it also
# checks each binary against the release's openeverest-checksums.txt.
#
# Run it from the root of the tap.

set -euo pipefail

PLATFORMS=(darwin-amd64 darwin-arm64 linux-amd64 linux-arm64)

die()
{
  echo "ERROR: $*" >&2
  exit 1
}

if [[ $# -lt 2 || $# -gt 3 ]]
then
  echo "Usage: $0 <formula> <version> [repository]" >&2
  echo "Example: $0 openeverest 2.0.0" >&2
  exit 64
fi

FORMULA=$1
VERSION=$2
REPOSITORY=${3:-openeverest/openeverest}

# --- Validation ---------------------------------------------------------------

if [[ ! ${VERSION} =~ ^([0-9]+)\.([0-9]+)\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]
then
  die "version '${VERSION}' is not X.Y.Z or X.Y.Z-<pre-release>, without a leading v."
fi
MAJOR=$((10#${BASH_REMATCH[1]}))
MINOR_VERSION="${MAJOR}.$((10#${BASH_REMATCH[2]}))"

if [[ ! ${REPOSITORY} =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]
then
  die "repository '${REPOSITORY}' is not owner/name."
fi

case "${FORMULA}" in
  everestctl)
    [[ ${MAJOR} -eq 1 ]] || die "everestctl is the OpenEverest 1.x CLI and takes only 1.x versions, not ${VERSION}."
    CHECKSUMS=""
    ;;
  openeverest)
    [[ ${MAJOR} -ge 2 ]] || die "openeverest is the OpenEverest 2 CLI and takes only 2.x and later versions, not ${VERSION}."
    CHECKSUMS="openeverest-checksums.txt"
    ;;
  *)
    die "unknown formula '${FORMULA}': use everestctl or openeverest."
    ;;
esac

TEMPLATE="templates/${FORMULA}.rb.in"
FORMULA_FILE="Formula/${FORMULA}.rb"
[[ -f ${TEMPLATE} ]] || die "${TEMPLATE} not found. Run this from the root of the tap."

BASE_URL="https://github.com/${REPOSITORY}/releases/download/v${VERSION}"

sha256()
{
  if command -v sha256sum >/dev/null
  then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

download()
{
  echo "==> Downloading $1"
  curl -fsSL --retry 3 -o "$2" "${BASE_URL}/$1" || die "could not download ${BASE_URL}/$1."
}

# --- Download and hash the binaries -------------------------------------------

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

if [[ -n ${CHECKSUMS} ]]
then
  download "${CHECKSUMS}" "${TMP_DIR}/${CHECKSUMS}"
fi

SED_ARGS=(
  -e "s|@VERSION@|${VERSION}|g"
  -e "s|@MINOR_VERSION@|${MINOR_VERSION}|g"
  -e "s|@REPOSITORY@|${REPOSITORY}|g"
)
for platform in "${PLATFORMS[@]}"
do
  asset="${FORMULA}-${platform}"
  download "${asset}" "${TMP_DIR}/${asset}"
  sha=$(sha256 "${TMP_DIR}/${asset}")
  echo "    SHA-256: ${sha}"

  if [[ -n ${CHECKSUMS} ]]
  then
    # sha256sum writes "<sha>  <file>", or "<sha> *<file>" in binary mode.
    want=$(awk -v f="${asset}" '$2 == f || $2 == "*" f {print $1}' "${TMP_DIR}/${CHECKSUMS}")
    [[ -n ${want} ]] || die "${CHECKSUMS} has no checksum for ${asset}."
    [[ ${sha} == "${want}" ]] || die "${asset} has SHA-256 ${sha}, but ${CHECKSUMS} says ${want}."
  fi

  placeholder="SHA256_$(echo "${platform}" | tr '[:lower:]-' '[:upper:]_')"
  SED_ARGS+=(-e "s|@${placeholder}@|${sha}|g")
done

# --- Write the formula --------------------------------------------------------

sed "${SED_ARGS[@]}" "${TEMPLATE}" >"${TMP_DIR}/formula.rb"
if grep -nE '@[A-Z0-9_]+@' "${TMP_DIR}/formula.rb" >&2
then
  die "${TEMPLATE} has placeholders this script doesn't fill."
fi
mkdir -p Formula
mv "${TMP_DIR}/formula.rb" "${FORMULA_FILE}"

echo "==> Wrote ${FORMULA_FILE} for ${FORMULA} ${VERSION} from ${REPOSITORY}"
