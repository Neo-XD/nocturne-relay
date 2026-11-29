# Builds upstream Limusic's Listen Together relay, unchanged, at a pinned commit.
# Pinned toolchain so a redeploy months later builds the same thing.
FROM rust:1.99.1-bookworm AS build
ARG LIMUSIC_COMMIT=843dda1cf2b760f3fcd1ef5f1ff362f5338362cc
WORKDIR /src
RUN git init limusic \
 && git -C limusic remote add origin https://github.com/SimoHypers/limusic.git \
 && git -C limusic fetch --depth 1 origin "$LIMUSIC_COMMIT" \
 && git -C limusic checkout --quiet FETCH_HEAD
WORKDIR /src/limusic
RUN cargo build --release --locked -p sync-server

FROM debian:bookworm-slim
RUN useradd --system --uid 10001 relay
COPY --from=build /src/limusic/target/release/limusic-sync /usr/local/bin/limusic-sync
USER relay
ENV RUST_LOG=info
# Render sets PORT; the relay reads it and defaults to 8080.
EXPOSE 8080
CMD ["limusic-sync"]
