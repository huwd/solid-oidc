# syntax=docker/dockerfile:1

# The sandbox's stubs. Not published: build it with sandbox/compose.yaml.
# The base is the broker's build image, pinned by digest; Dependabot proposes
# updates. openssl creates the sandbox's certificate on first start.

FROM node:26.15.0-trixie-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818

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
