# syntax=docker/dockerfile:1

# Pure runtime image: the binary is built on the host, not inside Docker.
# Build it first with `cargo build --release` from this directory.
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --create-home --shell /usr/sbin/nologin webs

COPY webs-rs /usr/local/bin/webs-rs

USER webs

# Matches the environment variables supported by webs-rs server (and the
# original Node implementation). Override these at `docker run`.
ENV SERVER_ADDRESS=0.0.0.0 \
    PORT=8388 \
    PASSWORD=8PSD4kHrcGkujU72k9aS1uCw \
    METHOD=aes-256-cfb \
    RUST_LOG=info

EXPOSE 8388

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD bash -c 'exec 3<>/dev/tcp/127.0.0.1/${PORT:-8388}' || exit 1

ENTRYPOINT ["/usr/local/bin/webs-rs"]
CMD ["server"]
