#!/usr/bin/env bash
# Update Formula/kbox.rb to a released kbox version.
#
# Downloads the source tag tarball and the macOS release archives for the
# given tag, computes their sha256 checksums, and rewrites the version in the
# formula URLs plus the checksums.
#
# Set GITHUB_TOKEN when kbox or its releases are not publicly readable. The
# source tarball must come from the archive URL below: the api.github.com
# tarball of the same tag is not byte-identical, and the formula's sha256 must
# match the URL Homebrew fetches. Release assets with a token must go through
# the API (gh): github.com refuses token auth on /releases/download URLs.
#
# Usage: scripts/bump.sh vX.Y.Z
set -euo pipefail

tag="${1:?usage: scripts/bump.sh vX.Y.Z}"
version="${tag#v}"
repo="seclerp/kbox"
root="$(cd "$(dirname "$0")/.." && pwd)"
formula="${root}/Formula/kbox.rb"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

old_version="$(grep -m1 -oE 'tags/v[0-9]+(\.[0-9]+)+\.tar\.gz' "${formula}" | sed -E 's|tags/v([0-9.]+)\.tar\.gz|\1|')"
if [[ -z "${old_version}" ]]
then
  echo "error: could not read the current version from ${formula}" >&2
  exit 1
fi

src_sha=""
arm_sha=""
intel_sha=""

fetch()
{
  # fetch URL DEST
  local url="$1" dest="$2"
  local args=(-fL --retry 3 -o "${dest}")
  if [[ -n "${GITHUB_TOKEN:-}" ]]
  then
    args+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  fi
  curl "${args[@]}" "${url}"
}

fetch "https://github.com/${repo}/archive/refs/tags/${tag}.tar.gz" "${tmp}/src.tar.gz"
src_sha="$(shasum -a 256 "${tmp}/src.tar.gz" | cut -d' ' -f1)"

for arch in aarch64-apple-darwin x86_64-apple-darwin
do
  asset="kbox-${tag}-${arch}.zip"
  if [[ -n "${GITHUB_TOKEN:-}" ]]
  then
    GH_TOKEN="${GITHUB_TOKEN}" gh release download "${tag}" -R "${repo}" -D "${tmp}" -p "${asset}" --clobber
  else
    fetch "https://github.com/${repo}/releases/download/${tag}/${asset}" "${tmp}/${asset}"
  fi
  sha="$(shasum -a 256 "${tmp}/${asset}" | cut -d' ' -f1)"
  case "${arch}" in
    aarch64-apple-darwin) arm_sha="${sha}" ;;
    x86_64-apple-darwin) intel_sha="${sha}" ;;
    *) echo "error: unknown arch: ${arch}" >&2 && exit 1 ;;
  esac
done

sed -i '' "s|v${old_version}|v${version}|g" "${formula}"

awk -v arm="${arm_sha}" -v intel="${intel_sha}" -v src="${src_sha}" '
  /aarch64-apple-darwin/ { arm_pending = 1 }
  /x86_64-apple-darwin/ { intel_pending = 1 }
  /^  sha256 / { gsub(/"[0-9a-f]*"/, "\"" src "\"") }
  /^      sha256 / {
    if (arm_pending) { gsub(/"[0-9a-f]*"/, "\"" arm "\""); arm_pending = 0 }
    else if (intel_pending) { gsub(/"[0-9a-f]*"/, "\"" intel "\""); intel_pending = 0 }
  }
  { print }
' "${formula}" >"${formula}.tmp" && mv "${formula}.tmp" "${formula}"

echo "Updated ${formula} to version ${version} (src: ${src_sha}, arm: ${arm_sha}, intel: ${intel_sha})"
