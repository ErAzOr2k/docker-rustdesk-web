FROM alpine:3.22 AS downloader

ARG WEB_VERSION
ARG WEB_SHA256

RUN apk add --no-cache curl

RUN test -n "$WEB_VERSION" && \
    test -n "$WEB_SHA256" && \
    curl -fsSL \
      "https://github.com/temandroid/rustdesk-web/releases/download/${WEB_VERSION}/rustdesk-web.tar.gz" \
      -o /tmp/web.tar.gz && \
    echo "${WEB_SHA256}  /tmp/web.tar.gz" | sha256sum -c - && \
    mkdir -p /web && \
    tar -xzf /tmp/web.tar.gz -C /web && \
    test -f /web/index.html && \
    test -f /web/main.dart.js

FROM nginx:alpine

ARG WEB_VERSION

LABEL org.opencontainers.image.title="RustDesk Web"
LABEL org.opencontainers.image.description="Self-hosted native RustDesk Web Client"
LABEL org.opencontainers.image.source="https://github.com/ErAzOr2k/docker-rustdesk-web"
LABEL org.opencontainers.image.version="${WEB_VERSION}"
LABEL org.opencontainers.image.licenses="AGPL-3.0-only"

COPY --from=downloader /web/ /usr/share/nginx/html/web/
COPY nginx.conf /etc/nginx/templates/default.conf.template
COPY start.sh /docker-entrypoint.d/15-rustdesk-config.sh

RUN apk add --no-cache jq && \
    chmod 755 /docker-entrypoint.d/15-rustdesk-config.sh

ENV RUSTDESK_BACKEND=rustdesk-server \
    RUSTDESK_ID_PORT=21118 \
    RUSTDESK_RELAY_PORT=21119 \
    RUSTDESK_ID_SERVER="" \
    RUSTDESK_API_SERVER="" \
    RUSTDESK_KEY="" \
    NGINX_ENVSUBST_FILTER="^RUSTDESK_"

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
    CMD wget -q -O /dev/null http://127.0.0.1/web/index.html || exit 1
