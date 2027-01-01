#!/bin/bash
# Installs Ghidra for rea's native analysis (decompiling compiled programs) in a cloud session.
# rea 7.x needs Ghidra 12.2 or newer, which needs a JDK 25; the cloud image only has 21, so Temurin 25 comes too
# (Ubuntu's openjdk-25 package downloads too slowly here).
# Keep both paths in sync with GHIDRA_INSTALL_DIR and JAVA_HOME in .mcp.json.
set -euo pipefail

VERSION=12.2
DATE=20261016
SHA256=2c2cd776db3c1f6a097ba418922378ac3649cadd5e844a6f5f088ae628a7be67
DEST=/opt/ghidra_${VERSION}_PUBLIC

JDK_VERSION=25.0.5
JDK_BUILD=8
JDK_SHA256=68982529869257d0ee6b824ec5aa270ff8b118bb438670da0b97ebdab178d7fb
JDK_DEST=/opt/jdk-${JDK_VERSION}+${JDK_BUILD}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [ -x "$JDK_DEST/bin/javac" ]; then
  echo "JDK $JDK_VERSION already installed at $JDK_DEST"
else
  curl -fsSL -o "$tmp/jdk.tar.gz" \
    "https://github.com/adoptium/temurin25-binaries/releases/download/jdk-${JDK_VERSION}%2B${JDK_BUILD}/OpenJDK25U-jdk_x64_linux_hotspot_${JDK_VERSION}_${JDK_BUILD}.tar.gz"
  echo "$JDK_SHA256  $tmp/jdk.tar.gz" | sha256sum -c -
  tar xzf "$tmp/jdk.tar.gz" -C /opt
  echo "JDK $JDK_VERSION installed at $JDK_DEST"
fi

if [ -x "$DEST/support/analyzeHeadless" ]; then
  echo "Ghidra $VERSION already installed at $DEST"
else
  curl -fsSL -o "$tmp/ghidra.zip" \
    "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_${VERSION}_build/ghidra_${VERSION}_PUBLIC_${DATE}.zip"
  echo "$SHA256  $tmp/ghidra.zip" | sha256sum -c -
  unzip -q "$tmp/ghidra.zip" -d /opt
  echo "Ghidra $VERSION installed at $DEST"
fi
