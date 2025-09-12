FROM ubuntu:24.04

# Avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Update system and install comprehensive X11/graphics packages to match WSL
RUN apt-get update && apt-get install -y \
    git \
    software-properties-common \
    fontconfig \
    curl \
    wget \
    xvfb \
    x11-apps \
    x11-utils \
    x11-xserver-utils \
    libx11-6 \
    libx11-dev \
    libxext6 \
    libxrender1 \
    libxtst6 \
    libxi6 \
    libxrandr2 \
    libxss1 \
    libasound2t64 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Add Inkscape PPA and install Inkscape with all dependencies
RUN add-apt-repository ppa:inkscape.dev/stable \
    && apt-get update \
    && apt-get install -y \
        inkscape \
        libgtk-3-0 \
        libgtk-3-dev \
        libcairo2-dev \
        libpango1.0-dev \
        libpangoxft-1.0-0 \
        libglib2.0-dev \
        libgdk-pixbuf2.0-dev \
        libxml2-dev \
        libxslt1-dev \
        dbus-x11 \
        --install-recommends \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Set up environment variables for fontconfig
ENV FONTCONFIG_PATH=/etc/fonts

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
