# Haven sync server
#   docker build -t haven-sync-server .
#   docker run -d -p 127.0.0.1:3000:3000 -v haven-data:/data haven-sync-server

# ---- build: install production dependencies (native modules need a compiler
#      only when no prebuilt binary matches the platform) ----
FROM node:24-bookworm-slim AS build
WORKDIR /app
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 make g++ \
 && rm -rf /var/lib/apt/lists/*
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force

# ---- runtime ----
FROM node:24-bookworm-slim
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=3000 \
    DB_PATH=/data/haven.db
WORKDIR /app

COPY --from=build /app/node_modules ./node_modules
COPY package.json server.js app.js config.js db.js cli.js ./
COPY lib ./lib
COPY middleware ./middleware
COPY routes ./routes

RUN mkdir -p /data && chown node:node /data
USER node
VOLUME ["/data"]
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD ["node", "-e", "fetch('http://127.0.0.1:' + (process.env.PORT || 3000) + '/health').then((r) => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]

CMD ["node", "server.js"]
