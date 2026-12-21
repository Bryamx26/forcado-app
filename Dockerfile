# Production : build avec Node complet, exécution sur images distroless (ni shell ni gestionnaire de paquets).
# docker compose construit deux cibles : api et web.
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev && mkdir -p data

FROM gcr.io/distroless/nodejs22-debian12:nonroot AS api
WORKDIR /app
ENV NODE_ENV=production PORT=3001
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/server ./server
COPY --from=build /app/shared ./shared
# data/ appartient à nonroot : repli sur fichiers si Redis n'est pas configuré.
COPY --from=build --chown=nonroot:nonroot /app/data ./data
EXPOSE 3001
CMD ["server/index.js"]

# shortcut: Chainguard ne publie gratuitement que le tag latest, épingler un digest pour des builds reproductibles.
FROM cgr.dev/chainguard/nginx:latest AS web
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
