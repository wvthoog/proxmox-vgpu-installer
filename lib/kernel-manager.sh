#!/bin/bash
# lib/kernel-manager.sh - Kernel management functions
# Part of proxmox-vgpu-installer v1.8
# Handles kernel version detection, downgrade, and header installation

# Check if kernel version is 6.17 or higher (including 7.x)
is_kernel_617_or_higher() {
    local current_kernel
    current_kernel=$(uname -r | sed 's/-pve.*//')
    version_ge "$current_kernel" "6.17"
}

# Check if kernel version is incompatible with NVIDIA driver (6.17+, 7.x+)
is_kernel_incompatible_with_driver() {
    local current_kernel
    current_kernel=$(uname -r | sed 's/-pve.*//')
    # Check if kernel is 6.17 or higher (includes 7.x)
    version_ge "$current_kernel" "6.17"
}

# Ensure kernel headers are installed
ensure_kernel_headers() {
    local kernel_release
    kernel_release=$(uname -r)

    # Check if headers already installed
    if dpkg -s "pve-headers-$kernel_release" >/dev/null 2>&1; then
        log_info "Kernel headers already installed for $kernel_release"
        return 0
    fi

    log_info "Kernel headers not found for $kernel_release"
    log_info "Attempting to install headers..."

    # Try pve-headers first
    log_info "Installing headers for kernel $kernel_release"
    if ! run_command "Installing pve-headers-$kernel_release" "info" "apt install -y pve-headers-$kernel_release"; then
        log_warn "Falling back to linux-headers-$kernel_release"
        run_command "Installing linux-headers-$kernel_release" "info" "apt install -y linux-headers-$kernel_release"
    fi
}

# Downgrade kernel to 6.14 for vGPU unlock compatibility (v1.75)
downgrade_kernel_for_vgpu() {
    local target_kernel="6.14.11-4-pve"
    
    log_warn "Current kernel $(uname -r) is 6.17 or higher."
    log_warn "Downgrading to kernel $target_kernel for vGPU patch compatibility."
    echo ""
    
    # Install older kernel and headers
    log_info "Installing proxmox-kernel-$target_kernel..."
    run_command "Installing proxmox-kernel-$target_kernel" "info" "apt install -y proxmox-kernel-$target_kernel"
    
    log_info "Installing proxmox-headers-$target_kernel..."
    run_command "Installing proxmox-headers-$target_kernel" "info" "apt install -y proxmox-headers-$target_kernel"
    
    # Pin the kernel to prevent automatic upgrades
    log_info "Pinning kernel $target_kernel..."
    run_command "Pinning kernel $target_kernel" "info" "proxmox-boot-tool kernel pin $target_kernel"
    
    log_info "Kernel downgraded to $target_kernel and pinned."
    set_config_value "KERNEL_DOWNGRADED" "1"
    
    return 0
}

# Check if kernel downgrade is needed for vGPU unlock
check_kernel_compatibility() {
    local vgpu_support="${1:-$VGPU_SUPPORT}"
    
    # Only check for vgpu_unlock scenarios
    if [ "$vgpu_support" != "Yes" ]; then
        return 0
    fi
    
    # Check if kernel is 6.17 or higher
    if is_kernel_617_or_higher; then
        log_warn "Kernel 6.17+ detected with vGPU unlock mode."
        log_warn "Kernel downgrade required for patch compatibility."
        return 1
    fi
    
    return 0
}

# Get current kernel version
get_kernel_version() {
    uname -r
}

# Get kernel major version (e.g., "6.17" from "6.17.0-1-pve")
get_kernel_major_version() {
    uname -r | sed 's/-pve.*//'
}

# Check if kernel is pinned
is_kernel_pinned() {
    proxmox-boot-tool kernel list 2>/dev/null | grep -q "pinned"
}

# Unpin kernel
unpin_kernel() {
    log_info "Unpinning kernel..."
    run_command "Unpinning kernel" "info" "proxmox-boot-tool kernel unpin"
}

# Pin specific kernel version
pin_kernel() {
    local kernel_version="$1"
    
    if [ -z "$kernel_version" ]; then
        log_error "Kernel version not specified"
        return 1
    fi
    
    log_info "Pinning kernel $kernel_version..."
    run_command "Pinning kernel $kernel_version" "info" "proxmox-boot-tool kernel pin $kernel_version"
}

# List available kernels
list_kernels() {
    log_info "Available kernels:"
    proxmox-boot-tool kernel list 2>/dev/null || dpkg -l | grep -E 'proxmox-kernel|pve-kernel' | awk '{print $2}'
}

# Install specific kernel version
install_kernel() {
    local kernel_version="$1"
    
    if [ -z "$kernel_version" ]; then
        log_error "Kernel version not specified"
        return 1
    fi
    
    log_info "Installing kernel $kernel_version..."
    run_command "Installing proxmox-kernel-$kernel_version" "info" "apt install -y proxmox-kernel-$kernel_version"
    
    log_info "Installing headers for $kernel_version..."
    run_command "Installing proxmox-headers-$kernel_version" "info" "apt install -y proxmox-headers-$kernel_version"
}

# Remove old kernels (cleanup)
cleanup_old_kernels() {
    log_info "Cleaning up old kernels..."
    
    # Get current kernel
    local current_kernel
    current_kernel=$(uname -r)
    
    log_warn "Current kernel: $current_kernel (will be preserved)"
    
    # List installed kernels
    local installed_kernels
    installed_kernels=$(dpkg -l | grep -E 'proxmox-kernel|pve-kernel' | awk '{print $2}')
    
    log_info "Installed kernels:"
    echo "$installed_kernels"
    
    # Prompt for confirmation
    if confirm_action "Do you want to remove old kernels (excluding current)?"; then
        run_command "Removing old kernels" "info" "apt autoremove -y --purge"
        log_info "Old kernels removed"
    else
        log_info "Kernel cleanup skipped"
    fi
}

# Reinstall current kernel headers
reinstall_current_headers() {
    local kernel_release
    kernel_release=$(uname -r)
    
    log_info "Reinstalling headers for current kernel: $kernel_release"
    run_command "Reinstalling headers" "info" "apt install --reinstall -y proxmox-headers-$kernel_release"
}

# Check if DKMS is installed
check_dkms_installed() {
    dpkg -s dkms >/dev/null 2>&1
}

# Install DKMS if not present
ensure_dkms() {
    if check_dkms_installed; then
        log_info "DKMS already installed"
        return 0
    fi
    
    log_info "Installing DKMS..."
    run_command "Installing DKMS" "info" "apt install -y dkms"
}

# Get DKMS module status
get_dkms_status() {
    local module_name="${1:-nvidia}"
    dkms status "$module_name" 2>/dev/null || echo "No DKMS modules found for $module_name"
}

# Module loaded indicator
module_init "kernel-manager.sh"
