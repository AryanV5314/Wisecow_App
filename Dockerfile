
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/usr/games:/usr/bin:/bin"

# Install application dependencies and health-check utility
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash \
        netcat-openbsd \
        fortune-mod \
        fortunes-min \
        cowsay \
        ca-certificates \
        curl && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY wisecow.sh /app/wisecow.sh

RUN chmod 755 /app/wisecow.sh && \
    chown -R 10001:10001 /app

USER 10001:10001

EXPOSE 4499

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -fsS http://127.0.0.1:4499/ || exit 1

CMD ["/bin/bash", "/app/wisecow.sh"]
