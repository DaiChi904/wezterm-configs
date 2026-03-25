FROM johnnymorganz/stylua:latest AS stylua
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

COPY --from=stylua /stylua /usr/local/bin/stylua

RUN stylua --version
