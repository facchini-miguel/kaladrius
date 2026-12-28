# Documentation site (decisions 067 and 073): Docusaurus builds the static pages, Caddy serves them.
#   docker build -t kaladrius-docs docs
FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /site
COPY package.json package-lock.json ./
COPY adapters ./adapters
RUN npm ci --no-audit --no-fund
COPY . ./
RUN npm run build

FROM caddy:2-alpine@sha256:003a97808e781aa9f7e75cc2f43d34d461099031faf5e20faefb9f61126836f0
COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=build /site/build /srv
EXPOSE 80
