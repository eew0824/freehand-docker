FROM node:lts-trixie-slim AS node
FROM python:3.12-slim-trixie

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash git curl ca-certificates xz-utils unzip libatomic1 libstdc++6 ripgrep \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && node --version && npm --version && npx --version

RUN pip install --no-cache-dir git+https://github.com/microsoft/FreeHand.git

ENV FREEHAND_HOME=/freehand-home
WORKDIR /work
ENTRYPOINT ["freehand"]
