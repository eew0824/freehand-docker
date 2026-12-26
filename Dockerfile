FROM node:lts-trixie-slim AS node
FROM python:3.12-slim-trixie

ARG DEBIAN_MIRROR=https://deb.debian.org
RUN sed -Ei "s|^URIs: https?://deb[.]debian[.]org/|URIs: ${DEBIAN_MIRROR%/}/|" /etc/apt/sources.list.d/debian.sources \
    && rm -f /etc/apt/apt.conf.d/docker-clean \
    && echo 'Acquire::Retries "5";' > /etc/apt/apt.conf.d/80-retries

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update \
    && apt-get install -y --no-install-recommends \
        bash git curl ca-certificates xz-utils unzip libatomic1 libstdc++6 ripgrep

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && node --version && npm --version && npx --version

ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    NODE_PATH=/usr/local/lib/node_modules

RUN --mount=type=cache,target=/root/.npm npm install -g playwright

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    playwright install-deps chromium

ARG TARGETARCH
RUN --mount=type=cache,id=freehand-playwright-${TARGETARCH},target=/root/.cache/ms-playwright,sharing=locked \
    PLAYWRIGHT_BROWSERS_PATH=/root/.cache/ms-playwright playwright install --only-shell chromium \
    && cp -a /root/.cache/ms-playwright/. "$PLAYWRIGHT_BROWSERS_PATH/" \
    && node -e "require('playwright').chromium.launch().then(browser => browser.close())"

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install git+https://github.com/microsoft/FreeHand.git

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends socat

COPY scripts/web.sh /usr/local/bin/freehand-web
RUN sed -i 's/\r$//' /usr/local/bin/freehand-web

ENV FREEHAND_HOME=/freehand-home
WORKDIR /work
ENTRYPOINT ["freehand"]
