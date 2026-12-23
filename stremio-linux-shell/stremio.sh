#!/bin/bash
export SERVER_PATH=/usr/share/stremio/server.js
# For MPV to work alongside GTK: https://github.com/Stremio/stremio-linux-shell/commit/3ce00e2291ed96ca01951a6a050ac2934736bb23
export LC_NUMERIC=C
# Video acceleration with Vulkan for Intel: https://github.com/Stremio/stremio-linux-shell/commit/cacc1249da045fa6a1d30d3d15049855ecb3e08a
export ANV_DEBUG="video-decode,video-encode"

# https://github.com/Stremio/stremio-linux-shell/blob/main/data/stremio.sh
# Use GSK OpenGL renderer for Nvidia cards
VENDOR=$(glxinfo | grep "OpenGL vendor string:" | sed 's/.*: //')
RENDERER=$(glxinfo | grep "OpenGL renderer string:" | sed 's/.*: //')
if echo "$VENDOR $RENDERER" | grep -qi "NVIDIA"; then
    export GSK_RENDERER=opengl
elif [ -d /proc/driver/nvidia ] && echo "$VENDOR" | grep -qiE "Intel|AMD"; then
    # Hybrid graphics: probing the NVIDIA card keeps it awake until the app exits
    # https://github.com/Stremio/stremio-linux-shell/issues/202
    MESA_EGL=/usr/share/glvnd/egl_vendor.d/50_mesa.json
    [ -f "$MESA_EGL" ] && export __EGL_VENDOR_LIBRARY_FILENAMES="${__EGL_VENDOR_LIBRARY_FILENAMES:-$MESA_EGL}"
    export VK_LOADER_DRIVERS_DISABLE="${VK_LOADER_DRIVERS_DISABLE:-*nvidia*}"
    export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:--1}"
fi

# Use the systems self-hosted stremio-web if available
if command -v stremio-web >/dev/null 2>&1; then
    /usr/bin/stremio-web &
    STREMIO_WEB_PID=$!
    URL_ARG="--url http://localhost:8080"
fi

# Older builds can leave a user-local schema that shadows the system schema.
GSETTINGS_SCHEMA_DIR=/usr/lib/stremio /usr/lib/stremio/stremio $URL_ARG "$@"

if [ -n "$STREMIO_WEB_PID" ]; then
    kill $STREMIO_WEB_PID
fi
