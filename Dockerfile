# docker-vela: entorno de desarrollo de Central VELA.
# Tambien es la especificacion del servidor de produccion (Ubuntu 24.04, Python 3.12),
# salvo Node, que solo vive aqui: produccion recibe el dist ya compilado.
FROM ubuntu:24.04

ARG NODE_VERSION=22.12.0

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Mexico_City \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# python3-venv: el backend usa backend/.venv (make instalar-api)
# mariadb-client: make esquema (mysql -h mariadb)
# mdbtools: importador del GS-01 (DEPENDENCIAS.md, [C] 2026-10-28)
# procps (pkill), bsdutils (script), make, openssh-client (scp/ssh): Makefile del repo
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl xz-utils tzdata \
      python3 python3-venv \
      mariadb-client \
      mdbtools \
      make procps bsdutils openssh-client \
      iproute2 iputils-ping dnsutils netcat-openbsd \
    && ln -sf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone \
    && (command -v mysql || ln -s "$(command -v mariadb)" /usr/local/bin/mysql) \
    && rm -rf /var/lib/apt/lists/*

# Node 22 en version fija, del sitio oficial y con su suma verificada.
RUN set -eu; \
    case "$(dpkg --print-architecture)" in \
      amd64) arq=x64 ;; \
      arm64) arq=arm64 ;; \
      *) echo "arquitectura no soportada"; exit 1 ;; \
    esac; \
    archivo="node-v${NODE_VERSION}-linux-${arq}.tar.xz"; \
    cd /tmp; \
    curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/${archivo}"; \
    curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt" | grep " ${archivo}\$" | sha256sum -c -; \
    tar -xJf "${archivo}" -C /usr/local --strip-components=1 --no-same-owner; \
    rm -f "${archivo}"; \
    node --version; npm --version

WORKDIR /workspace
CMD ["sleep", "infinity"]
