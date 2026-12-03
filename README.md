# Docker RustDesk Web

A lightweight Docker image for the native RustDesk
browser client using NGINX and the open-source
temandroid/rustdesk-web project.

No virtual desktop, Selkies, X11 or Wayland required.

## Features

- Native browser-based remote desktop
- RustDesk OSS server support
- Environment-based configuration
- WebSocket reverse proxy
- AMD64 and ARM64 images
- Automated upstream release builds
- Version-specific Docker tags

## Docker image

    ghcr.io/erazor2k/docker-rustdesk-web:latest

## Installation

Copy .env.example to .env and configure your server.

    docker compose up -d

HTTPS is recommended and required for several browser APIs.

## Environment variables

| Variable | Description | Default |
|---|---|---|
| RUSTDESK_ID_SERVER | Public ID server hostname | Required |
| RUSTDESK_KEY | Public RustDesk server key | Required |
| RUSTDESK_BACKEND | Internal backend hostname | rustdesk-server |
| RUSTDESK_ID_PORT | HBBS WebSocket port | 21118 |
| RUSTDESK_RELAY_PORT | HBBR WebSocket port | 21119 |
| RUSTDESK_API_SERVER | Optional API URL | Empty |

The API endpoint returns HTTP 404 in this OSS deployment.
Setting an API URL does not install or proxy a Pro API.

## Reverse proxy

Route the public web-client hostname to container port 80.

The container handles these WebSocket endpoints:

- /ws/id
- /ws/relay

If the RustDesk server advertises a different public relay
hostname, that hostname must also route /ws/relay to this
container.

Do not change existing native TCP/UDP RustDesk endpoints.

## Updates

GitHub Actions checks upstream releases daily and builds
multi-architecture Docker images.

    docker compose pull
    docker compose up -d

To roll back, replace latest with a known working version tag.

## Security

Use HTTPS and restrict access to trusted users.
Keep the WebSocket backend ports restricted to trusted networks.

Never publish the private RustDesk server key, credentials
or production environment files.

## Backup

Back up your production Compose and environment files,
RustDesk database, and server identity keys separately.

This repository contains the deployment code, not server data.

## Upstream

https://github.com/temandroid/rustdesk-web

https://github.com/rustdesk/rustdesk

This project packages the upstream client without modifying
its compiled application code.

Corresponding source and original notices are available
through the upstream release and its source link.

License: AGPL-3.0-only.
