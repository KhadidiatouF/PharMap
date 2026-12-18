# ---- Dépendances (dev comprises : CLI Prisma) ----
FROM node:22-alpine AS deps
WORKDIR /app
COPY package*.json ./
COPY prisma ./prisma
COPY prisma.config.ts ./
# prisma generate (postinstall) lit DATABASE_URL : valeur fictive au build uniquement
ENV DATABASE_URL="postgresql://build:build@localhost:5432/build"
RUN npm ci

# ---- Migrations + données de démo (service « migrate » du docker-compose) ----
FROM deps AS migrate
CMD ["sh", "-c", "npx prisma migrate deploy && npx prisma db execute --file prisma/seed.sql"]

# ---- Build ----
FROM deps AS build
COPY . .
RUN npm run build && npm prune --omit=dev

# ---- Image d'exécution ----
FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --from=build --chown=node:node /app/package.json ./
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
  CMD wget -qO- http://localhost:3000/api/v1/health || exit 1
CMD ["node", "dist/index.js"]
