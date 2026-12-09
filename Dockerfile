FROM node:26-alpine AS build
WORKDIR /opt/app
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts \
  && rm -rf /opt/app/node_modules/redis/heroku

FROM node:26-alpine AS run
WORKDIR /opt/app
COPY --chown=node:node --from=build /opt/app ./
COPY --chown=node:node . ./
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
RUN find /opt/app -type f \( \
  -name "package-lock.json" -o \
  -name "Gemfile.lock" -o \
  -name "npm-shrinkwrap.json" -o \
  -name "yarn.lock" -o \
  -name "pnpm-lock.yaml" \
\) -delete
RUN chown node:node /opt/app
EXPOSE 1337
USER node
CMD ["node", "app"]
