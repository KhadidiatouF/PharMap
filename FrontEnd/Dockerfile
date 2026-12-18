# ---- Build Angular (navigateur + serveur SSR) ----
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx ng build

# ---- Serveur SSR Node ----
FROM node:22-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production PORT=4000
COPY --from=build --chown=node:node /app/dist/pharmaps-web ./dist/pharmaps-web
USER node
EXPOSE 4000
CMD ["node", "dist/pharmaps-web/server/server.mjs"]
