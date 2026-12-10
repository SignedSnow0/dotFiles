# Environment variables (also needed by non-interactive shells)
export EDITOR=nvim
export LLVM_SYS_181_PREFIX=/lib/llvm18/
export ANDROID_HOME=/opt/android-sdk
export VULKAN_SDK=$HOME/vulkan/1.4.357.1

if not contains $VULKAN_SDK/lib $LD_LIBRARY_PATH
    set -gx LD_LIBRARY_PATH $VULKAN_SDK/lib $LD_LIBRARY_PATH
end
set -gx VK_LAYER_PATH $VULKAN_SDK/share/vulkan/explicit_layer.d
set -gx VK_ADD_LAYER_PATH $VULKAN_SDK/share/vulkan/explicit_layer.d

if not contains $VULKAN_SDK/lib/pkgconfig $PKG_CONFIG_PATH
    set -gx PKG_CONFIG_PATH $VULKAN_SDK/lib/pkgconfig $PKG_CONFIG_PATH
end

if not contains $VULKAN_SDK $CMAKE_PREFIX_PATH
    set -gx CMAKE_PREFIX_PATH $VULKAN_SDK $CMAKE_PREFIX_PATH
end
if not contains $VULKAN_SDK/lib/VulkanLoader $CMAKE_PREFIX_PATH
    set -gx CMAKE_PREFIX_PATH $VULKAN_SDK/lib/VulkanLoader $CMAKE_PREFIX_PATH
end

# Keep PATH additions global so scripts and non-interactive shells see them.
# fish_add_path ignores directories that do not exist.
fish_add_path $HOME/.local/bin $HOME/.flutter/flutter/bin \
    $ANDROID_HOME/tools $ANDROID_HOME/platform-tools \
    $ANDROID_HOME/cmdline-tools/latest/bin $HOME/.bun/bin

if status is-interactive
    set -g fish_greeting
    starship init fish | source
end
