# syntax=docker/dockerfile:1

# Install production dependencies with pnpm in a full Node image, then copy
# them into a distroless image that has no shell or package manager.
# Base images are pinned by digest; Dependabot proposes updates.

FROM node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389 AS dependencies

WORKDIR /app

# Node 25 and later no longer bundle Corepack, so install the pnpm version
# named in package.json directly.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN npm install --global "$(node --print 'require("./package.json").packageManager')" \
  && pnpm install --frozen-lockfile --prod

# The data directory must belong to the non-root user, so the broker can write
# its keys. A named volume mounted here copies this ownership when created.
RUN mkdir /data

FROM gcr.io/distroless/nodejs26-debian13:nonroot@sha256:ffa8a7545403036c94ec76674b5dbac2d425af2d679147cdf3e30180071487b7

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000
ENV DATA_DIR=/data

COPY --from=dependencies --chown=nonroot:nonroot /data /data
COPY --from=dependencies /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src

USER nonroot
EXPOSE 3000
VOLUME /data

# Exec form, with a long interval: Synology's kernel can leave shell-based
# healthchecks stuck in uninterruptible sleep under I/O pressure.
HEALTHCHECK --interval=2m --timeout=5s --start-period=10s --retries=3 \
  CMD ["/nodejs/bin/node", "src/bin/healthcheck.ts"]

# The distroless entrypoint is Node itself.
CMD ["src/bin/main.ts"]
