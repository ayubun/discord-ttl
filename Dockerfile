###
###  layer 1: install deps & compile typescript
###
FROM oven/bun:alpine
#
WORKDIR /usr/app
COPY bun.lock package.json tsconfig.json /usr/app/
ADD drizzle /usr/app/drizzle
ADD src /usr/app/src
#
RUN bun install --frozen-lockfile
RUN bun compile
# keep build tools out of the final image
RUN rm -rf node_modules && bun install --frozen-lockfile --production

###
###    (final)
###  layer 2: run
###
FROM oven/bun:alpine
#
RUN apk upgrade --no-cache
WORKDIR /usr/app
COPY --from=0 /usr/app/node_modules /usr/app/node_modules
COPY --from=0 /usr/app/dist /usr/app/dist
COPY --from=0 /usr/app/drizzle /usr/app/drizzle
#
CMD bun run /usr/app/dist/app.js
