FROM node:24.24.0-trixie-slim

ARG APP_VERSION=dev
ARG VCS_REF=unknown
ARG BUILD_DATE=unknown
LABEL org.opencontainers.image.title="pdf-unlock" \
      org.opencontainers.image.source="https://github.com/jituboss/unlock-pdf" \
      org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.revision="${VCS_REF}" \
      org.opencontainers.image.created="${BUILD_DATE}"

# Install qpdf
RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get install -y --no-install-recommends qpdf \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV NODE_ENV=production

# Install dependencies from the lockfile
COPY package.json package-lock.json ./
# npm/npx/corepack are build tools: the runtime only needs `node`. Dropping them removes npm's bundled deps (tar etc.) from the image.
RUN npm ci --omit=dev && npm cache clean --force \
  && rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack

# Copy app files
COPY server.js ./
COPY public ./public

# Run as non-root. Temp files go to /tmp/unlock-pdf (see UPLOAD_DIR in server.js).
USER node

EXPOSE 3000
CMD ["node", "server.js"]
