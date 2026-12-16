# One image serves the PWA and the API on the same origin (cookies, no CORS).

FROM node:24-alpine AS web
RUN npm install -g pnpm@11.19.0
WORKDIR /app
COPY pnpm-workspace.yaml package.json pnpm-lock.yaml tsconfig.base.json ./
COPY packages/domain/package.json packages/domain/
COPY apps/web/package.json apps/web/
RUN pnpm install --frozen-lockfile --filter @forge/web...
COPY packages packages
COPY apps/web apps/web
# Git commit (Coolify build arg), reported with browser errors as the app version.
ARG SOURCE_COMMIT=""
ENV VITE_APP_VERSION=$SOURCE_COMMIT
RUN pnpm --filter @forge/web build

FROM golang:1.27-alpine AS server
WORKDIR /src
COPY apps/server/go.mod apps/server/go.sum ./
RUN go mod download
COPY apps/server ./
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /forge-server .

FROM alpine:3.23
RUN apk add --no-cache ca-certificates tzdata && adduser -D -H -u 10001 forge
ENV APP_ENV=production \
    PORT=3000 \
    HOST=0.0.0.0 \
    WEB_DIR=/app/web
WORKDIR /app
COPY --from=server /forge-server ./forge-server
COPY --from=web /app/apps/web/dist ./web
USER forge
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO- http://127.0.0.1:3000/api/health || exit 1
CMD ["./forge-server"]
