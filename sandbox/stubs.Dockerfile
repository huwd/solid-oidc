# syntax=docker/dockerfile:1

# The sandbox's stubs. Not published: build it with sandbox/compose.yaml.
# The base is the broker's build image, pinned by digest; Dependabot proposes
# updates. openssl creates the sandbox's certificate on first start.

FROM node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389

# hadolint ignore=DL3008
RUN apt-get update \
  && apt-get install --yes --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN npm install --global "$(node --print 'require("./package.json").packageManager')" \
  && pnpm install --frozen-lockfile --prod

COPY sandbox ./sandbox
RUN mkdir /certs && chown node:node /certs

USER node
ENV NODE_ENV=production
ENTRYPOINT ["sandbox/entrypoint.sh"]
