# docker-jet1090

Docker image for [jet1090](https://github.com/xoolive/jet1090), an ADS-B / Mode S decoder.

## Usage

```sh
docker run --rm ghcr.io/johnfitzy/docker-jet1090:<version> --help
```

Pass a Beast feed source to start decoding:

```sh
docker run --rm ghcr.io/johnfitzy/docker-jet1090:0.5.2 --source beast://192.168.1.10:30005
```

## Building locally

```sh
docker build --build-arg VERSION=0.5.2 -t jet1090:0.5.2 .
```

The `VERSION` arg controls which jet1090 release is downloaded from GitHub. It defaults to the value in the `ARG` line of the Dockerfile.

## Image contents

- Base: `debian:bookworm-slim`
- jet1090 binary at `/usr/local/bin/jet1090`
- Aircraft database pre-baked in (no outbound HTTP needed at runtime)
- Runs as non-root user (`appuser`, uid 1001)
