#!/bin/bash

# SimpleRewriter Installer
# This script builds and installs SimpleRewriter to your Applications folder

cd "/Users/10176445/Desktop/simple-rewriter/rewriter-mac"

echo "🏗️  Building SimpleRewriter Release Version..."
./quick_build.sh

if [ $? -eq 0 ]; then
    echo ""
    echo "📲 Installing to Applications folder..."
    sudo cp -R ./build/Release/SimpleRewriter.app /Applications/

    if [ $? -eq 0 ]; then
        echo "✅ SimpleRewriter successfully installed to /Applications/"
        echo ""
        echo "🎉 Installation Complete!"
        echo "📱 You can now:"
        echo "   • Find SimpleRewriter in Launchpad"
        echo "   • Open it from Applications folder"
        echo "   • Use Spotlight (⌘Space) to search 'SimpleRewriter'"
        echo ""
        echo "🔗 The app will appear in your menu bar when running"
        echo "⌨️  Use ⌘⇧O to open the main window anytime"
    else
        echo "❌ Installation failed. You may need administrator privileges."
    fi
else
    echo "❌ Build failed. Please check for errors above."
fi
