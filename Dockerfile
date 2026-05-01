# Flutter 3.19+ for building/testing the LeafLens app
FROM cirrusci/flutter:3.19.6

WORKDIR /app

# Install system dependencies for Linux desktop builds
RUN apt-get update && apt-get install -y \
    clang \
    cmake \
    ninja-build \
    pkg-config \
    libgtk-3-dev \
    liblzma-dev \
    lcov \
    && rm -rf /var/lib/apt/lists/*

# Pre-cache Flutter dependencies for faster builds
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# Default: run all tests
CMD ["flutter", "test"]
