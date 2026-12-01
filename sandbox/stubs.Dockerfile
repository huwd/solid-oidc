# syntax=docker/dockerfile:1

# The sandbox's stubs. Not published: build it with sandbox/compose.yaml.
# The base is the broker's build image, pinned by digest; Dependabot proposes
# updates. openssl creates the sandbox's certificate on first start.

FROM node:26.13.1-trixie-slim@sha256:abe7e5a82b61a8ef67b315b85497c9e65173387ccf2f4a029248184b8e020be5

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
