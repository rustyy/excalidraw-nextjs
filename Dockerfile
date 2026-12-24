# Pin base images by exact version and immutable multi-arch digest.
FROM node:24.24.0-alpine3.25@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS deps
WORKDIR /app
COPY package.json package-lock.json ./
# Block transitive install scripts during dependency installation.
RUN npm ci --ignore-scripts

FROM node:24.24.0-alpine3.25@sha256:deb5d6677935319519001805859a80efb24b45a7e9e291f574809f3b938eba6f AS build
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY package.json package-lock.json next.config.ts tsconfig.json ./
COPY app ./app
COPY scripts ./scripts
COPY public ./public
ENV NEXT_TELEMETRY_DISABLED=1
RUN node scripts/copy-excalidraw-fonts.mjs && ./node_modules/.bin/next build && chmod -R a-w /app/out

FROM nginxinc/nginx-unprivileged:1.31.7-alpine-slim@sha256:a8cb0f33d51fa107c96fd2bd3a71aaf564ec131e9d2bdf8700944f0ed8b170d7 AS runner
# Apply latest Alpine OS security patches and clear default Nginx files.
USER root
RUN apk upgrade --no-cache \
    && rm -rf /etc/nginx/conf.d/* /usr/share/nginx/html/*

# Copy Nginx config and static export owned by root:root (read-only to UID 101).
COPY --chown=0:0 --chmod=0444 nginx.conf /etc/nginx/nginx.conf
COPY --from=build --chown=0:0 /app/out /usr/share/nginx/html

USER 101
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q --spider http://127.0.0.1:3000/healthz || exit 1
ENTRYPOINT ["nginx", "-g", "daemon off;"]
