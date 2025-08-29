#!/bin/bash

# Simple Rewriter - Build Release App
# This script builds the app for distribution

set -e  # Exit on any error

PROJECT_DIR="/Users/10176445/Desktop/simple-rewriter/rewriter-mac"
PROJECT_NAME="SimpleRewriter"
SCHEME_NAME="SimpleRewriter"
BUILD_DIR="$PROJECT_DIR/build"
APPS_DIR="/Applications"

echo "🚀 Building SimpleRewriter for Release Distribution"
echo "================================================="

# Navigate to project directory
cd "$PROJECT_DIR"

# Clean any previous builds
echo "🧹 Cleaning previous builds..."
rm -rf "$BUILD_DIR"
xcodebuild clean -project "$PROJECT_NAME.xcodeproj" -scheme "$SCHEME_NAME" -configuration Release > /dev/null 2>&1

# Build for Release
echo "🔨 Building Release version..."
xcodebuild \
    -project "$PROJECT_NAME.xcodeproj" \
    -scheme "$SCHEME_NAME" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"

    # Find the built app
    APP_PATH=$(find "$BUILD_DIR/DerivedData" -name "*.app" -type d | head -1)

    if [ -n "$APP_PATH" ]; then
        echo "📱 App built at: $APP_PATH"

        # Copy to a clean location
        RELEASE_DIR="$PROJECT_DIR/Release"
        mkdir -p "$RELEASE_DIR"
        cp -R "$APP_PATH" "$RELEASE_DIR/"

        echo "📦 Release app copied to: $RELEASE_DIR/SimpleRewriter.app"

        # Optional: Copy to Applications folder
        echo ""
        read -p "🤔 Do you want to install SimpleRewriter.app to /Applications? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo "📲 Installing to Applications folder..."
            sudo cp -R "$RELEASE_DIR/SimpleRewriter.app" "$APPS_DIR/"
            echo "✅ SimpleRewriter.app installed to /Applications/"
            echo "🎉 You can now run SimpleRewriter from Launchpad or Applications folder!"
        else
            echo "📂 You can manually copy $RELEASE_DIR/SimpleRewriter.app to /Applications/"
        fi

        # Show app info
        echo ""
        echo "📊 App Information:"
        echo "   Size: $(du -sh "$RELEASE_DIR/SimpleRewriter.app" | cut -f1)"
        echo "   Location: $RELEASE_DIR/SimpleRewriter.app"
        echo "   Ready for distribution: YES"

        # Optional: Create DMG
        echo ""
        read -p "📀 Do you want to create a DMG file for distribution? (y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo "📀 Creating DMG file..."
            DMG_NAME="SimpleRewriter-$(date +%Y%m%d).dmg"
            hdiutil create -volname "SimpleRewriter" -srcfolder "$RELEASE_DIR/SimpleRewriter.app" -ov -format UDZO "$RELEASE_DIR/$DMG_NAME"
            echo "✅ DMG created: $RELEASE_DIR/$DMG_NAME"
        fi

    else
        echo "❌ Could not find built app"
        exit 1
    fi
else
    echo "❌ Build failed"
    exit 1
fi

echo ""
echo "🎊 All done! SimpleRewriter is ready to use!"
