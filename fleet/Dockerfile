# A virtual Clea device: the open-source Edgehog Device Runtime (the same
# agent Clea OS runs), connecting straight to the Data Orchestrator, with its
# own Docker daemon so it can run the containers Clea deploys to it.

FROM rust:1.99.0-bookworm AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      libudev-dev libdbus-1-dev pkg-config cmake clang libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch v0.12.5 \
      https://github.com/edgehog-device-manager/edgehog-device-runtime /src
WORKDIR /src
RUN cargo build --release --locked --features containers

FROM debian:bookworm-20261123-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      docker.io ca-certificates libudev1 libdbus-1-3 libsqlite3-0 iproute2 procps tini dbus rauc \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /src/target/release/edgehog-device-runtime /usr/bin/
COPY astarte-interfaces /usr/share/edgehog/astarte-interfaces
COPY rauc/system.conf rauc/keyring.pem /etc/rauc/
COPY rauc/de.pengutronix.rauc.conf /usr/share/dbus-1/system.d/
COPY rauc/custom-backend.sh /usr/lib/rauc/custom-backend.sh
COPY os-release /etc/os-release
COPY entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "--", "/entrypoint.sh"]
