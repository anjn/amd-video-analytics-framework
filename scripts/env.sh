#!/usr/bin/env bash
# Source this file from any working directory. Dependencies stay on this host,
# under the checkout, with no system library replacement or container runtime.
AMDVA_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export AMDVA_ROOT
export AMDVA_ROCM_ROOT="${AMDVA_ROCM_ROOT:-/opt/rocm/core-10.2}"
export AMDVA_MIGRAPHX_ROOT="${AMDVA_MIGRAPHX_ROOT:-/opt/rocm/extras-10}"
export ROCM_PATH="$AMDVA_ROCM_ROOT"
export HIP_PATH="$AMDVA_ROCM_ROOT"
export HIP_CLANG_PATH="$AMDVA_ROCM_ROOT/lib/llvm/bin"
export PATH="$AMDVA_ROOT/.deps/prefix/bin:$AMDVA_ROOT/.deps/venv/bin:$AMDVA_ROOT/.deps/sysroot/usr/bin:$AMDVA_ROCM_ROOT/bin:$PATH"
export PKG_CONFIG_PATH="$AMDVA_ROOT/.deps/prefix/lib/pkgconfig:$AMDVA_ROOT/.deps/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LD_LIBRARY_PATH="$AMDVA_ROOT/build:$AMDVA_ROOT/.deps/prefix/lib:$AMDVA_MIGRAPHX_ROOT/lib:$AMDVA_MIGRAPHX_ROOT/lib/migraphx/lib:$AMDVA_ROCM_ROOT/lib:$AMDVA_ROCM_ROOT/lib/migraphx/lib:$AMDVA_ROOT/.deps/sysroot/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
# Mesa's host VA driver must use the host DRM libraries, not the older copies
# in the rootless Qt sysroot. Keep other sysroot libraries at their usual priority.
for amdva_drm_lib in /usr/lib/x86_64-linux-gnu/libdrm.so.2 /usr/lib/x86_64-linux-gnu/libdrm_amdgpu.so.1; do
    if [[ -f "$amdva_drm_lib" && ":${LD_PRELOAD:-}:" != *":$amdva_drm_lib:"* ]]; then
        export LD_PRELOAD="${LD_PRELOAD:+$LD_PRELOAD:}$amdva_drm_lib"
    fi
done
unset amdva_drm_lib
export GST_PLUGIN_PATH="$AMDVA_ROOT/build/plugins:$AMDVA_ROOT/.deps/prefix/lib/gstreamer-1.0"
export GST_PLUGIN_SYSTEM_PATH="$AMDVA_ROOT/.deps/prefix/lib/gstreamer-1.0"
export GST_REGISTRY="$AMDVA_ROOT/.deps/gst-registry-host-drm.bin"
export BISON_PKGDATADIR="$AMDVA_ROOT/.deps/sysroot/usr/share/bison"
export M4="$AMDVA_ROOT/.deps/sysroot/usr/bin/m4"
# The host login environment overrides gfx1150 as gfx1151. Use real hardware.
unset HSA_OVERRIDE_GFX_VERSION HSA_ENABLE_SDMA
# Keep independent inference/preprocessing streams off shared hardware queues.
export GPU_MAX_HW_QUEUES="${GPU_MAX_HW_QUEUES:-32}"

# Rootless Qt runtime and development packages.
export QT_PLUGIN_PATH="$AMDVA_ROOT/.deps/sysroot/usr/lib/x86_64-linux-gnu/qt6/plugins"
export QT_XCB_GL_INTEGRATION=xcb_egl
export CMAKE_PREFIX_PATH="$AMDVA_ROOT/.deps/sysroot/usr${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
