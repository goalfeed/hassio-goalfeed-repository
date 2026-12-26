ARG BUILD_FROM
# hadolint ignore=DL3006
FROM $BUILD_FROM

# Set the version of the goalfeed binary you want to fetch
ARG GOALFEED_VERSION=v1.0.55
# sha256 of each release archive, from that release's goalfeed_<version>_checksums.txt.
# Update these together with GOALFEED_VERSION; the build fails if they do not match.
ARG GOALFEED_SHA256_AMD64=168f8582420abc3f10bb3ca78cdc14638006b5b3243dc5c261a6af4b13ccfe7d
ARG GOALFEED_SHA256_ARM64=345ad4f796a1d70d7a8af14bb6e14226c7accd185a23052e239da0276ef1c0bd


RUN ARCH=$(uname -m) && \
    FILE_VERSION=${GOALFEED_VERSION#v} && \
    case "${ARCH}" in \
    aarch64)   BINARY_ARCH="arm64"; EXPECTED_SHA256="${GOALFEED_SHA256_ARM64}" ;; \
    x86_64)    BINARY_ARCH="amd64"; EXPECTED_SHA256="${GOALFEED_SHA256_AMD64}" ;; \
    *)         echo "Unsupported architecture: ${ARCH}" >&2; exit 1 ;; \
    esac && \
    echo https://github.com/goalfeed/goalfeed/releases/download/${GOALFEED_VERSION}/goalfeed_${FILE_VERSION}_linux_${BINARY_ARCH}.tar.gz && \
    wget -O /tmp/goalfeed.tar.gz https://github.com/goalfeed/goalfeed/releases/download/${GOALFEED_VERSION}/goalfeed_${FILE_VERSION}_linux_${BINARY_ARCH}.tar.gz && \
    case "${EXPECTED_SHA256}" in \
    *[!0-9a-f]*|"") echo "No valid sha256 pinned for ${BINARY_ARCH}" >&2; exit 1 ;; \
    esac && \
    if [ "${#EXPECTED_SHA256}" -ne 64 ]; then echo "No valid sha256 pinned for ${BINARY_ARCH}" >&2; exit 1; fi && \
    echo "${EXPECTED_SHA256}  /tmp/goalfeed.tar.gz" > /tmp/goalfeed.sha256 && \
    sha256sum -c /tmp/goalfeed.sha256 && \
    tar -xzf /tmp/goalfeed.tar.gz -C / && \
    rm /tmp/goalfeed.tar.gz /tmp/goalfeed.sha256 && \
    chmod +x ./goalfeed

COPY run.sh /
RUN chmod a+x /run.sh
CMD ["./run.sh"]