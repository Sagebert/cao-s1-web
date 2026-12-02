FROM node:24.20.0-bookworm-slim AS build

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --include=dev
COPY tsconfig.json ./
COPY scripts ./scripts
COPY src ./src
COPY public ./public
COPY index.html ./
RUN npm run build

FROM node:24.20.0-bookworm-slim

WORKDIR /app
# Solo las rutas propias del contenedor sustituyen las rutas nativas del .env.
ENV NODE_ENV=production \
    NGINX_BIN=/usr/sbin/nginx \
    WEB_DIST=/app/dist \
    ENTRADASYA_LOCAL_DIR=/app/.local
RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /app/.local \
    && chown node:node /app/.local

COPY --from=build /app/dist ./dist
COPY --chown=node:node nginx/start.ts ./nginx/start.ts

USER node
EXPOSE 8080 8088
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD node -e "process.loadEnvFile('/app/.env');fetch('http://127.0.0.1:'+(process.env.WEB_PORT||8080)+'/health',{signal:AbortSignal.timeout(4000)}).then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "nginx/start.ts"]
