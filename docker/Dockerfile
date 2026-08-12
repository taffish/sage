ARG ALPINE_IMAGE=alpine:3.21@sha256:48b0309ca019d89d40f670aa1bc06e426dc0931948452e8491e3d65087abc07d

FROM ${ALPINE_IMAGE} AS fetcher

ARG SAGE_VERSION=0.14.7
ARG SAGE_RUNTIME_VERSION=0.14.6
ARG SAGE_TAG=v0.14.7
ARG SAGE_COMMIT=99407db6e3754b31a9b88b7316a0aee67293c93f
ARG SAGE_SOURCE_SHA256=894b59429a67dc22592fc65fca547ee6d67f8bada71d09f7c1a81524b65fe6da
ARG SAGE_AMD64_SHA256=7d7ea76e40a1f300dd2e01a68763a0e192a61f9fa7e6466c43961435861d17fe
ARG SAGE_ARM64_SHA256=a087fd82acc720157dbda6dc46afb36cec759908c0dd906d3c68b6898e4add5d
ARG TARGETARCH

RUN set -eux; \
    apk add --no-cache binutils ca-certificates curl

WORKDIR /tmp/sage

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) target="x86_64-unknown-linux-musl"; asset_sha256="${SAGE_AMD64_SHA256}" ;; \
      arm64) target="aarch64-unknown-linux-musl"; asset_sha256="${SAGE_ARM64_SHA256}" ;; \
      *) echo "unsupported Docker TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    asset="sage-v${SAGE_VERSION}-${target}.tar.gz"; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fL \
      "https://github.com/lazear/sage/releases/download/${SAGE_TAG}/${asset}" \
      -o "${asset}"; \
    echo "${asset_sha256}  ${asset}" | sha256sum -c -; \
    mkdir release; \
    tar -xzf "${asset}" -C release --strip-components=1; \
    test -x release/sage; \
    test -s release/LICENSE; \
    test -s release/README.md; \
    install -Dm0755 release/sage /opt/sage/bin/sage; \
    strip --strip-unneeded /opt/sage/bin/sage; \
    install -Dm0644 release/LICENSE /opt/sage/share/licenses/sage/LICENSE; \
    install -Dm0644 release/README.md /opt/sage/share/doc/sage/README.md; \
    mkdir -p /opt/sage/share/provenance; \
    printf '%s\n' \
      "upstream_repo=https://github.com/lazear/sage" \
      "upstream_tag=${SAGE_TAG}" \
      "upstream_commit=${SAGE_COMMIT}" \
      "package_version=${SAGE_VERSION}" \
      "runtime_version=${SAGE_RUNTIME_VERSION}" \
      "release_asset=${asset}" \
      "release_asset_sha256=${asset_sha256}" \
      "target_arch=${TARGETARCH}" \
      "target_triple=${target}" \
      "runtime_binary_sha256=$(sha256sum /opt/sage/bin/sage | awk '{print $1}')" \
      "note=The official v${SAGE_VERSION} source and binaries report runtime version ${SAGE_RUNTIME_VERSION}." \
      > /opt/sage/share/provenance/source.txt

RUN set -eux; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fL \
      "https://github.com/lazear/sage/archive/refs/tags/${SAGE_TAG}.tar.gz" \
      -o source.tar.gz; \
    echo "${SAGE_SOURCE_SHA256}  source.tar.gz" | sha256sum -c -; \
    mkdir source; \
    tar -xzf source.tar.gz -C source --strip-components=1; \
    grep -Fx 'version = "0.14.6"' source/crates/sage-cli/Cargo.toml >/dev/null; \
    grep -F 'read_mgf(path, file_id)' source/crates/sage-cli/src/main.rs >/dev/null; \
    grep -F 'semi_enzymatic' source/crates/sage-cloudpath/src/parquet.rs >/dev/null; \
    install -Dm0644 source/CHANGELOG.md /opt/sage/share/doc/sage/CHANGELOG.md; \
    install -Dm0644 source/DOCS.md /opt/sage/share/doc/sage/DOCS.md; \
    install -Dm0644 source/tests/Q99536.fasta \
      /opt/sage/share/testdata/Q99536.fasta; \
    install -Dm0644 source/tests/LQSRPAAPPAPGPGQLTLR.mzML \
      /opt/sage/share/testdata/LQSRPAAPPAPGPGQLTLR.mzML; \
    printf '%s\n' \
      "source_url=https://github.com/lazear/sage/archive/refs/tags/${SAGE_TAG}.tar.gz" \
      "source_sha256=${SAGE_SOURCE_SHA256}" \
      "source_tag_object=389551bfb4b9013fe6064685211776a22f554e72" \
      "source_tag_commit=${SAGE_COMMIT}" \
      >> /opt/sage/share/provenance/source.txt

FROM ${ALPINE_IMAGE}

LABEL org.opencontainers.image.title="sage" \
      org.opencontainers.image.description="TAFFISH wrapper for the Sage proteomics search engine" \
      org.opencontainers.image.source="https://github.com/lazear/sage" \
      org.opencontainers.image.version="0.14.7" \
      org.opencontainers.image.licenses="MIT"

ARG SAGE_VERSION=0.14.7
ARG SAGE_RUNTIME_VERSION=0.14.6

RUN set -eux; \
    apk add --no-cache ca-certificates

COPY --from=fetcher /opt/sage /opt/sage
COPY docker/sage-smoke.sh /usr/local/bin/sage-smoke
COPY docker/smoke-config.json /opt/sage/share/testdata/smoke-config.json
COPY docker/testdata/CaseSensitive/Fixture.MGF \
  /opt/sage/share/testdata/CaseSensitive/Fixture.MGF
COPY docker/testdata/README.md /opt/sage/share/testdata/README.md

RUN set -eux; \
    chmod 0755 /usr/local/bin/sage-smoke; \
    ln -s /opt/sage/bin/sage /usr/local/bin/sage; \
    echo '065980dbff29ddc1cebe79c0574549f336bf311b60b8d855bb369dffb0fe15f6  /opt/sage/share/testdata/CaseSensitive/Fixture.MGF' \
      | sha256sum -c -; \
    sage --version 2>&1 | grep -Fx "sage ${SAGE_RUNTIME_VERSION}" >/dev/null; \
    sage --help 2>&1 | grep -F 'Proteomics searching so fast it feels like magic!' >/dev/null; \
    sage-smoke buildtime /tmp/taf-sage-buildtime

ENV TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=sage \
    TAFFISH_VERSION=${SAGE_VERSION} \
    TAFFISH_RELEASE=1

WORKDIR /work
