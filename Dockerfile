FROM node:24.20.0-bookworm-slim AS build

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --include=dev --no-audit --no-fund
COPY tsconfig.json index.html ./
COPY scripts/build.ts ./scripts/build.ts
COPY src/ ./src/
COPY public/ ./public/
RUN npm run build

FROM ghcr.io/nginx/nginx-unprivileged:stable-alpine

ENV WEB_PORT=8080 \
    AUTH_PORT=3001 \
    EVENTS_PORT=3002 \
    ORDERS_PORT=3003 \
    TICKETS_PORT=3005 \
    CHECKIN_PORT=3007 \
    WEB_DIST=/app/dist \
    NGINX_ENVSUBST_OUTPUT_DIR=/tmp \
    NGINX_ENVSUBST_FILTER="^(WEB_PORT|AUTH_PORT|EVENTS_PORT|ORDERS_PORT|TICKETS_PORT|CHECKIN_PORT|WEB_DIST)$"

COPY --from=build /app/dist/ /app/dist/
COPY nginx/nginx.conf.template /etc/nginx/templates/entradasya.conf.template

USER 101:101
EXPOSE 8080 8088
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD wget -q -T 4 -O /dev/null "http://127.0.0.1:${WEB_PORT}/health" || exit 1

CMD ["nginx", "-p", "/tmp/", "-c", "/tmp/entradasya.conf"]
