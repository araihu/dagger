# syntax=docker/dockerfile:1.7

FROM ghcr.io/myoung34/docker-github-actions-runner:2.338.2-ubuntu-noble@sha256:23e3a4a1da30de5b462ad0ae13d901288e803a688075c3b9b5bb79b7148c07fa

ARG DAGGER_VERSION=1.0.0
ARG DAGGER_SHA256=c904337c5b2bb118dfbb56531a36e927bc32310211a13550c2c23bcb2de7db9d

USER root

RUN curl --fail --silent --show-error --location \
      "https://github.com/dagger/dagger/releases/download/v${DAGGER_VERSION}/dagger_v${DAGGER_VERSION}_linux_amd64.tar.gz" \
      --output /tmp/dagger.tar.gz \
    && printf '%s  %s\n' "${DAGGER_SHA256}" /tmp/dagger.tar.gz | sha256sum --check --strict \
    && tar --extract --gzip --file /tmp/dagger.tar.gz --directory /usr/local/bin dagger \
    && chmod 0755 /usr/local/bin/dagger \
    && rm /tmp/dagger.tar.gz \
    && test "$(dagger version --quiet | cut -d+ -f1)" = "v${DAGGER_VERSION}" \
    && test "$(/actions-runner/bin/Runner.Listener --version)" = "2.338.2"

LABEL org.opencontainers.image.title="Araihu Dagger runner" \
      org.opencontainers.image.description="GitHub Actions runner with a pinned Dagger CLI" \
      org.opencontainers.image.source="https://github.com/araihu/dagger" \
      org.opencontainers.image.licenses="MIT AND Apache-2.0"
