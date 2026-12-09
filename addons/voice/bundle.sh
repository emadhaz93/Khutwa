#!/usr/bin/env bash
set -eu
mkdir -p voice-build
cp addons/voice/{index.html,call.js} voice-build/
pkg=$(npm pack --silent --ignore-scripts peerjs@1.5.5)
tar -xOf "$pkg" package/dist/peerjs.min.js >voice-build/peer.min.js
tar -xOf "$pkg" package/LICENSE >voice-build/peer-license.txt
sha256sum voice-build/peer.min.js
