FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PIPX_HOME=/opt/pipx
ENV PIPX_BIN_DIR=/usr/local/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
    ansible \
    sshpass \
    openssh-client \
    pipx \
    ca-certificates \
    python3-apt \
    less \
  && rm -rf /var/lib/apt/lists/* \
  && pipx install ansible-lint

RUN mkdir -p /root/.ssh \
  && ssh-keyscan -H nodo-web nodo-servicios >> /root/.ssh/known_hosts 2>/dev/null || true

WORKDIR /proyecto
CMD ["sleep", "infinity"]