#!/usr/bin/env sh
# Grammar and spelling over the prose this repository writes. Mechanics have a right
# answer, so this fails rather than advises. The pre-push hook and the LTeX CI job both
# run it, from the ltex-cli-plus image that .github/ltex/Dockerfile pins. A machine needs
# Docker and nothing else.
#
# The file list is explicit rather than a glob: this is the prose we write, and
# CHANGELOG.md is generated text that belongs to nobody's grammar checker. Add new pages
# here as they appear.
set -eu

cd "$(dirname "$0")/.."

image=$(grep -oE -m 1 'ghcr\.io/alrayyes/ltex-cli-plus:[^[:space:]]+@sha256:[0-9a-f]{64}' .github/ltex/Dockerfile) || true
if [ -z "$image" ]; then
  echo "no ltex-cli-plus image in .github/ltex/Dockerfile" >&2
  exit 1
fi
if ! command -v docker >/dev/null 2>&1; then
  echo "lint-grammar needs docker, and it is not on PATH" >&2
  exit 1
fi

# ltex-cli-plus exits 3 when it finds something, not 1, so a check that tested for a
# specific code would pass a failing document.
exec docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/work:ro" -w /work \
  --entrypoint /usr/local/bin/ltex-cli-plus "$image" \
  --client-configuration=.ltex.json README.md CONTRIBUTING.md CLAUDE.md INSTALL.md
