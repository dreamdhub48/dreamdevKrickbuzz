FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json tsconfig.base.json ./
COPY packages/shared/package.json packages/shared/tsconfig.json packages/shared/
COPY apps/api/package.json apps/api/tsconfig.json apps/api/
COPY apps/web/package.json apps/web/tsconfig.json apps/web/

RUN npm ci

COPY packages/ packages/
COPY apps/ apps/

RUN npm run build

FROM node:22-alpine AS runner
WORKDIR /app
ENV NODE_ENV=production

COPY . .
# COPY --from=builder /app/package.json /app/package-lock.json ./
# COPY --from=builder /app/packages/shared/package.json packages/shared/
# COPY --from=builder /app/packages/shared/dist packages/shared/dist
# COPY --from=builder /app/apps/api/package.json apps/api/
# COPY --from=builder /app/apps/api/dist apps/api/dist
# COPY --from=builder /app/apps/api/src/db/migrations apps/api/dist/db/migrations
# COPY --from=builder /app/apps/web/dist apps/web/dist

RUN npm ci --omit=dev --workspace=@krikbuzz/shared --workspace=@krikbuzz/api

EXPOSE 4000
CMD ["npm", "start"]
