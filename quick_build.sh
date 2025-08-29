#!/bin/bash

# Quick Build Script - Just build and copy to Applications
cd "/Users/10176445/Desktop/simple-rewriter/rewriter-mac"

echo "🔨 Building SimpleRewriter for Release..."

# Build release version
xcodebuild \
    -project SimpleRewriter.xcodeproj \
    -scheme SimpleRewriter \
    -configuration Release \
    -derivedDataPath ./build \
    CONFIGURATION_BUILD_DIR=./build/Release \
    build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    echo "📦 App location: ./build/Release/SimpleRewriter.app"

    # Show file size
    echo "📊 App size: $(du -sh ./build/Release/SimpleRewriter.app | cut -f1)"

    echo ""
    echo "🚀 To install to Applications folder, run:"
    echo "   sudo cp -R ./build/Release/SimpleRewriter.app /Applications/"
    echo ""
    echo "📂 Or drag ./build/Release/SimpleRewriter.app to your Applications folder"
else
    echo "❌ Build failed"
    exit 1
fi
