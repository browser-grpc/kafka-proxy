# Kafka over gRPC — proxy

What this is: the runnable **gateway** between `kafka-grpc` clients and a broker. It is not a client library — applications use the `kafka-grpc` generated stubs to talk to it, or `kafka-native` for direct in-process Kafka access with no gRPC. Decision guide: [KAFKA.md](KAFKA.md) ("Which Kafka package do I need?").

A Rust proxy that exposes an Apache Kafka or Redpanda cluster as
the generated `grpcdc.kafka.v1.Kafka` gRPC service (see
[KAFKA.md](KAFKA.md)). Generated clients in every language —
from the main [grpc-over-datachannels](https://github.com/browser-grpc/grpc-over-datachannels)
repo, browser and native — reach Kafka through it over stdio,
length-prefixed TCP, or a WebRTC DataChannel.

**Watch:** [Kafka over gRPC: A Rust Kafka Proxy With Generated Clients](https://youtu.be/KJ98a4ApZ4E) — narrated walkthrough with a live demo against Apache Kafka. Background: [Kafka over gRPC](https://c100k.blogspot.com/2026/10/kafka-over-grpc-rust-kafka-proxy-with.html) on the project blog.

This repository is a generated export (version v0.52.0); the
proxy sources live in `apps/kafka-proxy/` in the source repo; this export carries the proxy crate at its root.


## Support

If this project saves you time, Bitcoin tips help keep it maintained — gratefully accepted at [bc1qxmuahw98un4e5j84we4yptxncsy83c4pcx3dln](bitcoin:bc1qxmuahw98un4e5j84we4yptxncsy83c4pcx3dln).

## Run

```sh
docker run --rm ghcr.io/browser-grpc/kafka-proxy:latest \
  --tcp 0.0.0.0:50201 --broker kafka:9092
```

Or build it here:

```sh
docker build -f docker/kafka-proxy.Dockerfile -t kafka-proxy .
cd rust && cargo build --release --features kafka-tls,webrtc \
  --example kafka_proxy
```

## Tests

The binary end-to-end suite spawns this proxy and drives it
over TCP with the generated client (produce/consume roundtrip
with offset checks, plus reconnect to the same proxy process),
against real Apache Kafka and Redpanda fixtures inside Docker
— nothing to install. The exhaustive service-level Kafka suite
(groups, transactions, compression, streams) runs in the main
grpc-over-datachannels repo and in the kafka-native repo:

```sh
docker build -f docker/kafka-proxy-ci.Dockerfile -t kafka-proxy-ci .
docker run --rm kafka-proxy-ci
```

GitHub Actions runs the same image on every push.
