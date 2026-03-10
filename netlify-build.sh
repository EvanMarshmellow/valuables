#!/bin/bash

# Exit on error
set -e

echo "Installing Flutter..."

# Clone Flutter repository
git clone https://github.com/flutter/flutter.git -b stable --depth 1

# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Verify Flutter installation
flutter --version

# Navigate to project directory
cd frontend/valuables2

# Get dependencies
echo "Getting Flutter dependencies..."
flutter pub get

# Build web app
echo "Building Flutter web app..."
flutter build web --release

echo "Build complete!"
