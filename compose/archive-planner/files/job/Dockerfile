FROM node:24.24.0-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS base
FROM base AS build
WORKDIR /tmp
RUN npm pack --ignore-scripts --registry=https://registry.npmjs.org/ @primitivesystemsdev/first-worker@0.12.0 \
 && echo '3d704daf60a8ae8d94569e1191bb515ae90b522824df42501e546b65a2529e98  primitivesystemsdev-first-worker-0.12.0.tgz' | sha256sum -c - \
 && tar xzf primitivesystemsdev-first-worker-0.12.0.tgz
WORKDIR /planner
COPY plan.mts .
RUN node /tmp/package/examples/first-worker.mjs --init --from ./plan.mts#plan --separate-state

FROM base
WORKDIR /planner
COPY --from=build --chown=node:node /planner/ ./
USER node
ENTRYPOINT ["node", "first-job/worker.mjs"]
