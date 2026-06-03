# Use Debian Slim as the base image for a small footprint
FROM debian:stable-slim

# Set environment variables to avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive \
    PATH="/root/.local/bin:${PATH}" \
    NODE_DB_PATH="/root/.bitpingd/node.db"

# Install necessary system dependencies
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
    bash \
    tini \
    supervisor \
    curl \
    wget \
    unzip \
    expect \
    ca-certificates \
    procps && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set up working directory
WORKDIR /app

# Copy binaries and files from original images
COPY --from=bitping/bitpingd:latest /app/bitpingd /usr/local/bin/bitpingd
COPY --from=repocket/repocket:latest /app /app/repocket_app
COPY --from=proxyrack/pop:latest /app /app/proxyrack_app

# Setup Repocket
RUN ln -s /app/repocket_app/repocket /usr/local/bin/repocket

# Setup Proxyrack
# Proxyrack usually has a script or binary in /app
RUN ln -s /app/proxyrack_app/pop /usr/local/bin/proxyrack-pop || true

# Create directories for logs
RUN mkdir -p /var/log/supervisor /var/log/proxyrack /var/log/repocket /var/log/bitping

# Copy configuration files
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Entrypoint uses tini to manage child processes correctly
ENTRYPOINT ["tini", "--"]
CMD ["/entrypoint.sh"]
