# Base image: Ubuntu 24.04
# Pre-installed: golang, node, git, and common development tools

FROM ubuntu:24.04

# Set environment variables to prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Shanghai

# Configure apt to use Aliyun mirror for faster downloads in China
RUN sed -i 's|http://ports\.ubuntu\.com/ubuntu-ports/|http://mirrors.aliyun.com/ubuntu-ports/|g' /etc/apt/sources.list.d/ubuntu.sources

RUN apt-get update && apt-get install -y --reinstall ca-certificates

RUN sed -i 's|http://mirrors.aliyun.com/ubuntu-ports/|https://mirrors.aliyun.com/ubuntu-ports/|g' /etc/apt/sources.list.d/ubuntu.sources

# Update package list and install common development tools
RUN apt-get install -y --no-install-recommends \
    # Essential tools
    curl \
    wget \
    git \
    vim \
    nano \
    htop \
    jq \
    net-tools \
    iputils-ping \
    dnsutils \
    # Build tools
    build-essential \
    cmake \
    make \
    automake \
    autoconf \
    libtool \
    pkg-config \
    # Version control
    mercurial \
    subversion \
    # Python (commonly needed)
    python3 \
    python3-pip \
    python3-venv \
    # Node.js and npm (if not using nvm)
    # nodejs \
    # npm \
    # Go (will be installed separately)
    # Golang will be installed via official method
    # Protocol Buffers compiler and plugins
    protobuf-compiler \
    libprotobuf-dev \
    libprotoc-dev \
    # Go development tools
    golang-go \
    # Wire dependency injection tool (install via go install)
    # golang-migrate (install via go install)
    # golangci-lint (install via go install)
    # Database clients (optional but common)
    # postgresql-client \
    mysql-client \
    sqlite3 \
    redis-tools \
    # System utilities
    zip \
    unzip \
    tar \
    gzip \
    bzip2 \
    xz-utils \
    lsof \
    tcpflow \
    # Documentation tools
    man \
    less \
    # Additional tools (from init.sh)
    httpie \
    # Cleanup
    && rm -rf /var/lib/apt/lists/* \
    && apt-get autoremove -y \
    && apt-get autoclean -y

# Install Go (latest stable version)
RUN wget http://host.docker.internal:8001/go1.26.0.linux-amd64.tar.gz \
    && tar -C /usr/local -xzf go1.26.0.linux-amd64.tar.gz \
    && rm go1.26.0.linux-amd64.tar.gz \
    && echo 'export PATH=$PATH:/usr/local/go/bin' >> /etc/profile \
    && echo 'export GOPATH=$HOME/go' >> /etc/profile \
    && echo 'export PATH=$PATH:$GOPATH/bin' >> /etc/profile

# Install Node.js (using NodeSource for latest LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Set npm registry to faster mirror in China
RUN npm config set registry https://registry.npmmirror.com

RUN npm install -g @anthropic-ai/claude-code

# Install uv (Python package manager)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# Verify installations
RUN go version && node --version && npm --version && git --version && claude --version

# Set working directory
WORKDIR /workspace

# Create log directory structure
RUN mkdir -p /logs/commands \
    && mkdir -p /logs/claude \
    && mkdir -p /logs/git \
    && mkdir -p /logs/safety

# Create a non-root user for security
RUN useradd -m -s /bin/bash developer \
    && chown -R developer:developer /workspace \
    && chown -R developer:developer /logs \
    && echo 'export PATH=$PATH:/home/developer/go/bin' >> /home/developer/.bashrc

# Switch to non-root user
USER developer

# Install Go development tools (protobuf, kratos, openapi, wire)
ENV GOPROXY=https://goproxy.cn
RUN go install google.golang.org/protobuf/cmd/protoc-gen-go@latest && \
    go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest && \
    go install github.com/go-kratos/kratos/cmd/kratos/v2@latest && \
    go install github.com/go-kratos/kratos/cmd/protoc-gen-go-http/v2@latest && \
    go install github.com/google/gnostic/cmd/protoc-gen-openapi@latest && \
    go install github.com/google/wire/cmd/wire@latest && \
    go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest && \
    go install -tags 'postgres' github.com/golang-migrate/migrate/v4/cmd/migrate@latest && \
    go clean -cache -modcache && \
    rm -rf ~/go/pkg/mod

# Copy Claude configuration file
COPY claude.json /home/developer/.claude.json

# Set default shell
SHELL ["/bin/bash", "-c"]

# Display welcome message
RUN echo "========================================" && \
    echo "Claude Vide Coding Environment Ready!" && \
    echo "========================================" && \
    echo "Go version:" && go version && \
    echo "Node version:" && node --version && \
    echo "NPM version:" && npm --version && \
    echo "Git version:" && git --version && \
    echo "Claude Code version:" && claude --version && \
    echo "========================================" && \
    echo "Workspace: /workspace" && \
    echo "Logs: /logs (shared with host)" && \
    echo "User: developer" && \
    echo "========================================"

# Default command
CMD ["/bin/bash"]
