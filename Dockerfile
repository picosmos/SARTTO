FROM ubuntu:22.04

# Avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Update system and install basic packages
RUN apt-get update && apt-get install -y \
    git \
    software-properties-common \
    fontconfig \
    curl \
    wget \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Add Inkscape PPA and install Inkscape
RUN add-apt-repository ppa:inkscape.dev/stable \
    && apt-get update \
    && apt-get install -y inkscape \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create necessary directories
RUN mkdir -p /repository /export /root/.local/share/fonts

# Set working directory
WORKDIR /repository

# Clone the SARTTO repository during image build
RUN git clone https://github.com/picosmos/SARTTO.git .

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Set the entrypoint
ENTRYPOINT ["/entrypoint.sh"]
