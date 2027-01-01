# Kafka proxy — generated. DO NOT EDIT.
#   docker build -f docker/kafka-proxy.Dockerfile -t kafka-proxy .
#   docker run --rm kafka-proxy --tcp 0.0.0.0:50201 --broker kafka:9092
FROM scratch AS candidate
FROM rust:1-bookworm AS build
WORKDIR /src
COPY Cargo.toml ./Cargo.toml
COPY src ./src
RUN --mount=type=bind,from=candidate,target=/candidate if [ -f /candidate/kafka-proxy-ci.toml ]; then set -- --config /candidate/kafka-proxy-ci.toml; fi; cargo build "$@" --release --features kafka-tls
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/kafka_proxy /usr/local/bin/kafka_proxy
ENTRYPOINT ["kafka_proxy"]
CMD ["--help"]
