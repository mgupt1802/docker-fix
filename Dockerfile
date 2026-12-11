# stage 1
FROM node:24 AS base
WORKDIR /app

# stage 2
FROM base AS deps
COPY package.json package-lock.json ./
RUN mount=type=cache=/root/.npm npm ci --omit dev

#stag3
FROM base AS builder
COPY package.json package-lock.json ./
RUN mount=type=cache=/root/.npm npm ci
COPY . .
RUN npm run build

# stage 4
FROM node:24-alpine AS runtime
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./package.json
USER node
EXPOSE 3000
CMD ["node","dist/index.ts"]