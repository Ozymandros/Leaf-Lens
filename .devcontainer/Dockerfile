FROM cirrusci/flutter:3.19.6

# Install additional system dependencies for Linux desktop builds
RUN apt-get update && apt-get install -y \
    clang \
    cmake \
    ninja-build \
    pkg-config \
    libgtk-3-dev \
    liblzma-dev \
    lcov \
    && rm -rf /var/lib/apt/lists/*

# Pre-install Flutter dependencies
WORKDIR /workspace
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
