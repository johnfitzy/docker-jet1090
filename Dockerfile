# jet1090 — ADS-B / Mode S decoder
# https://github.com/xoolive/jet1090
#
# debian:bookworm-slim: satisfies the glibc >= 2.35 requirement and is ~30MB.
# Alpine (musl) is unsupported upstream; distroless won't work as the installer
# needs /bin/sh, tar, mktemp, etc.
FROM debian:bookworm-slim
ARG VERSION=0.5.2

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    xz-utils \
    libsoapysdr0.8 \
    && rm -rf /var/lib/apt/lists/*

# Env vars must be passed to sh directly — they don't cross the pipe boundary.
# JET1090_DISABLE_UPDATE suppresses the self-updater binary (irrelevant in a container).
# JET1090_NO_MODIFY_PATH stops the installer touching ~/.profile, ~/.bashrc, etc.
RUN curl --proto '=https' --tlsv1.2 -LsSf \
    https://github.com/xoolive/jet1090/releases/download/v${VERSION}/jet1090-installer.sh \
    | JET1090_DISABLE_UPDATE=1 JET1090_NO_MODIFY_PATH=1 sh \
    && mv /root/.cargo/bin/jet1090 /usr/local/bin/jet1090 \
    && rm -rf /root/.cargo \
    && apt-get purge -y curl xz-utils \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/false --uid 1001 appuser
USER appuser

# Bake the aircraft database into the image so it doesn't need outbound HTTP at runtime.
RUN jet1090 --update-db

ENTRYPOINT ["jet1090"]
CMD ["--help"]
