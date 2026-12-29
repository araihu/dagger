#!/usr/bin/env bash
set -euo pipefail

readonly expected_version="v1.0.0"

dagger_version() {
  dagger version --quiet | cut -d+ -f1
}

if [[ "${RUNNER_ENVIRONMENT:-}" == "self-hosted" ]] &&
  command -v dagger >/dev/null &&
  [[ "$(dagger_version)" == "$expected_version" ]]; then
  printf 'Verified Dagger CLI %s (%s)\n' "$expected_version" "$RUNNER_ENVIRONMENT"
  exit 0
fi

if [[ "${RUNNER_ENVIRONMENT:?RUNNER_ENVIRONMENT is required}" == "github-hosted" || "$RUNNER_ENVIRONMENT" == "self-hosted" ]]; then
  test "${RUNNER_OS:?RUNNER_OS is required}" = Linux
  case "${RUNNER_ARCH:?RUNNER_ARCH is required}" in
    X64)
      archive="dagger_v1.0.0_linux_amd64.tar.gz"
      expected_sha256="c904337c5b2bb118dfbb56531a36e927bc32310211a13550c2c23bcb2de7db9d"
      ;;
    ARM64)
      archive="dagger_v1.0.0_linux_arm64.tar.gz"
      expected_sha256="3bd21392876d756babee16db158187a142f774a9c30f74a6cd04f4c5994053b0"
      ;;
    *)
      echo "Unsupported GitHub runner architecture: ${RUNNER_ARCH}" >&2
      exit 1
      ;;
  esac
  install_dir="${RUNNER_TEMP:?RUNNER_TEMP is required}/dagger-v1.0.0/bin"
  download="${RUNNER_TEMP}/dagger-v1.0.0/${archive}"
  mkdir -p "$install_dir" "$(dirname "$download")"
  curl --fail --silent --show-error --location \
    --output "$download" \
    "https://github.com/dagger/dagger/releases/download/v1.0.0/${archive}"
  printf '%s  %s\n' "$expected_sha256" "$download" | sha256sum --check --strict
  tar --extract --gzip --file "$download" --directory "$install_dir" dagger
  chmod 0755 "$install_dir/dagger"
  printf '%s\n' "$install_dir" >> "${GITHUB_PATH:?GITHUB_PATH is required}"
  PATH="$install_dir:$PATH"
elif [[ "$RUNNER_ENVIRONMENT" != "self-hosted" ]]; then
  echo "Unsupported runner environment: ${RUNNER_ENVIRONMENT}" >&2
  exit 1
fi

command -v dagger >/dev/null
resolved_version="$(dagger_version)"
if [[ "$resolved_version" != "$expected_version" ]]; then
  echo "Dagger CLI version mismatch: got ${resolved_version:-empty}, want $expected_version" >&2
  exit 1
fi
printf 'Verified Dagger CLI %s (%s)\n' "$resolved_version" "$RUNNER_ENVIRONMENT"
