#!/bin/bash
cd "/Users/10176445/Desktop/simple-rewriter/rewriter-mac"

echo "🔨 Building SimpleRewriter..."
xcodebuild -project SimpleRewriter.xcodeproj -scheme SimpleRewriter build -configuration Debug > build.log 2>&1

if [ $? -eq 0 ]; then
    echo "✅ Build succeeded!"
    echo "🚀 Launching app..."
    open /Users/10176445/Library/Developer/Xcode/DerivedData/SimpleRewriter-*/Build/Products/Debug/SimpleRewriter.app
else
    echo "❌ Build failed. Checking errors..."
    grep -E "(error:|warning:|BUILD FAILED)" build.log | tail -10
fi
