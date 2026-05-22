# AGENT.md - Development Handoff & Context

This file provides comprehensive guidance for AI agents (Kiro, Claude, etc.) working on this repository.

## Quick Context

**Project**: Proxmox vGPU Installer v1.8  
**Status**: Stable release (main branch)  
**Key Features**: Auto-discovery host drivers, auto-generated guest drivers, kernel 7.x support  
**Key Files**: `proxmox-installer.sh`, `lib/*.sh`, `driver_patches.json`, `gpu_info.db`

---

## Development History & Architecture

### Project Overview
This repository contains a comprehensive Bash script that automates the installation and configuration of NVIDIA vGPU drivers on Proxmox VE 7, 8, and 9 hypervisors. The project handles the complex process of setting up vGPU support including driver installation, patching, licensing, and system configuration with support for both native vGPU and vgpu_unlock capabilities.

### Main Components
- **proxmox-installer.sh** - Main installer (v1.8, supports driver 16.x-20.1)
- **lib/*.sh** - Modular components (repo, kernel, driver, GPU detection, etc.)
- **config.txt** - Runtime configuration (step, driver version, vGPU support)
- **gpu_info.db** - SQLite database with GPU compatibility info
- **driver_patches.json** - Patch-to-driver mapping

### Installation Process
1. **Step 1**: System preparation (repos, GPU detection, IOMMU, kernel modules)
2. **Reboot**: Apply kernel changes
3. **Step 2**: Driver installation, patching, SR-IOV, guest drivers, licensing

### Key Features
- **Smart Download**: File existence check + MD5 verification
- **Repository Format Support**: Auto-detect `*.list` (Proxmox 7/8) vs `*.sources` (Proxmox 9)
- **Kernel Compatibility**: Auto-detect kernel 7.x and suggest vGPU 20.0 or kernel downgrade
- **Secure Boot**: Custom module signing with MOK enrollment
- **Multi-GPU**: Intelligent GPU selection with passthrough for others
- **Guest Drivers**: Built-in catalog with Linux & Windows drivers

---

## v1.8 Features & Improvements

### 1. Auto-Discovery Host Drivers
**File**: `lib/host-drivers-auto.sh`  
**Feature**: Host drivers auto-discovered from alist.homelabproject.cc
- Crawls vGPU directory for available versions via API
- Finds Host_Drivers/NVIDIA-Linux-x86_64-*-vgpu-kvm.run files
- Fallback: downloads and extracts ZIP format (e.g., 20.1)
- No MD5 checks needed - completely future-proof
- Smart caching: skips re-download if file already exists and is valid

### 2. Auto-Generated Guest Drivers
**File**: `lib/guest-drivers-auto.sh`  
**Feature**: Guest driver URLs auto-generated from Google Cloud Storage
- Online catalog reload before downloads
- Automatic URL construction from vGPU branch and driver versions
- Easy maintenance - just update version mapping table

### 3. Kernel 7.x Support
**File**: `proxmox-installer.sh`, `lib/kernel-manager.sh`  
**Feature**: Added vGPU 20.0 and 20.1 drivers for Proxmox VE 9.2+ with kernel 7.x
- Support for kernel 7.0.2-6-pve and later versions
- Removed unnecessary kernel compatibility checks

### 4. Repository Manager Fix
**File**: `lib/repo-manager.sh`  
**Fix**: Replaced sed with awk for better bash compatibility
- Fixes duplicate repository warnings on Proxmox 9.2+

### 5. SR-IOV Service
**File**: `proxmox-installer.sh`  
**Feature**: Automatic SR-IOV enablement for native vGPU cards
- Installs pve-nvidia-vgpu-helper package
- Enables pve-nvidia-sriov@ALL.service automatically
- Shows vGPU virtual functions after installation

### 6. Smart Download Management
**Files**: `lib/host-drivers-auto.sh`, `proxmox-installer.sh`  
**Feature**: All drivers now skip re-download if file already exists
- Host drivers: checks if .run file is executable
- ZIP files: validates with unzip -t before extraction
- Guest drivers: skips if file already present

### 7. Better Download Tools
**Feature**: Switched to wget for all downloads
- Better progress display with time and speed estimates
- More reliable than curl for large files

---

## Current Driver Support

| Version | Host Driver | Linux Guest | Windows Guest | Notes |
|---------|-------------|-------------|---------------|-------|
| 20.1 | 595.71.03 | 595.71.05 | 596.36 | Kernel 7.x, ZIP format |
| 20.0 | 595.58.02 | 595.58.03 | 595.97 | Kernel 7.x ✓ |
| 19.5 | 580.159.01 | 580.159.03 | 582.53 | ✓ |
| 19.4 | 580.126.08 | 580.126.09 | 582.16 | ✓ |
| 19.3 | 580.105.06 | 580.105.08 | 581.80 | ✓ |
| 19.2 | 580.95.02 | 580.95.05 | 581.42 | ✓ |
| 19.1 | 580.82.02 | 580.82.07 | 581.15 | ✓ |
| 19.0 | 580.65.05 | 580.65.06 | 580.88 | ✓ |
| 18.4 | 570.172.07 | 570.172.08 | 573.48 | ✓ |
| 18.3 | 570.158.02 | 570.158.01 | 573.39 | ✓ |
| 18.2 | 570.148.06 | 570.148.08 | 573.07 | ✓ |
| 18.1 | 570.133.10 | 570.133.20 | 572.83 | ✓ |
| 18.0 | 570.124.03 | 570.124.06 | 572.60 | ✓ |
| 17.6 | 550.163.02 | 550.163.01 | 553.74 | ✓ |
| 17.5 | 550.144.02 | 550.144.03 | 553.62 | ✓ |
| 17.4 | 550.127.06 | 550.127.05 | 553.24 | ✓ |
| 17.3 | 550.90.05 | 550.90.07 | 552.74 | ✓ |
| 17.1 | 550.54.16 | 550.54.15 | 551.78 | ✓ |
| 17.0 | 550.54.10 | 550.54.14 | 551.61 | ✓ |
| 16.9 | 535.230.02 | 535.230.02 | 539.19 | ✓ |
| 16.8 | 535.216.01 | 535.216.01 | 538.95 | ✓ |
| 16.7 | 535.183.04 | 535.183.06 | 538.78 | ✓ |
| 16.5 | 535.161.05 | 535.161.08 | 538.46 | ✓ |
| 16.2 | 535.129.03 | 535.129.03 | 537.70 | ✓ |
| 16.1 | 535.104.06 | 535.104.06 | 537.24 | ✓ |
| 16.0 | 535.54.06 | 535.54.06 | 536.40 | ✓ |

---

## Key Implementation Details

### Repository Format Support
- **Proxmox 7/8** (Debian 11/12): Uses `*.list` format
- **Proxmox 9** (Debian 13/trixie): Uses `*.sources` format
- **Auto-detection**: Script detects OS codename and chooses format
- **Enterprise handling**: Properly disables enterprise repos in both formats

### Smart Download Features
- **File existence check**: Skips download if file exists
- **MD5 verification**: Validates existing files
- **Backup mechanism**: Backs up old files before re-downloading
- **User feedback**: Clear notifications about download decisions

### Kernel Compatibility
- **Kernel 7.x**: Requires vGPU 20.0+ (595.58.02+)
- **Kernel 6.14-6.16**: Works with vGPU 19.x
- **Kernel 6.17+**: Requires downgrade to 6.14 for vGPU 19.x

## Guest Driver URL Pattern

Guest drivers follow a predictable pattern from Google Cloud Storage. Reference: [NVIDIA GRID Drivers Table](https://docs.cloud.google.com/compute/docs/gpus/grid-drivers-table)

**URL Pattern**:
```
https://storage.googleapis.com/nvidia-drivers-us-public/GRID/vGPU{VERSION}/{FILENAME}
```

**Filename Pattern**:
- **Linux vWS**: `NVIDIA-Linux-x86_64-{DRIVER_VERSION}-grid.run`
- **Windows vWS**: `{DRIVER_VERSION}_grid_win10_win11_server2022_server_2025_dch_64bit_international.exe`

**Example (vGPU 20.0)**:
- Linux: `https://storage.googleapis.com/nvidia-drivers-us-public/GRID/vGPU20.0/NVIDIA-Linux-x86_64-595.58.03-grid.run`
- Windows: `https://storage.googleapis.com/nvidia-drivers-us-public/GRID/vGPU20.0/595.97_grid_win10_win11_server2022_server_2025_dch_64bit_international.exe`

**To Update Guest Drivers**:
1. Check [NVIDIA GRID Drivers Table](https://docs.cloud.google.com/compute/docs/gpus/grid-drivers-table) for new releases
2. Extract Linux and Windows driver versions for each vGPU branch
3. Update `proxmox-installer.sh` guest driver catalog (lines ~146-150) with new URLs
4. Test downloads to verify URLs are accessible

---

When testing new features:

1. **Repository Configuration**
   - [ ] Check `/etc/apt/sources.list.d/` for duplicates
   - [ ] Verify `apt update` has no warnings
   - [ ] Test on both Proxmox 8 and 9

2. **Driver Installation**
   - [ ] Test with vGPU 20.0 on kernel 7.x
   - [ ] Test with vGPU 19.x on kernel 6.14
   - [ ] Verify MD5 checksums match
   - [ ] Check `nvidia-smi vgpu` output

3. **Guest Drivers**
   - [ ] Verify Linux guest driver URLs work
   - [ ] Verify Windows guest driver URLs work
   - [ ] Check file names match exactly

4. **Kernel Management**
   - [ ] Test kernel downgrade prompt on kernel 7.x
   - [ ] Verify kernel pinning works
   - [ ] Check reboot process

---

## Common Commands

```bash
# Run installer
sudo bash proxmox-installer.sh

# Debug mode
sudo bash proxmox-installer.sh --debug

# Check logs
tail -f debug.log

# Verify GPU support
nvidia-smi vgpu
mdevctl types

# Check repositories
apt update 2>&1 | grep -i "configured multiple times"

# Check kernel
uname -r
```

---

## File Structure

```
proxmox-vgpu-installer/
├── proxmox-installer.sh          # Main installer script
├── lib/
│   ├── common.sh                 # Common functions & logging
│   ├── config.sh                 # Configuration management
│   ├── driver-manager.sh         # Driver handling & downloads
│   ├── kernel-manager.sh         # Kernel management & downgrade
│   ├── secure-boot.sh            # Secure Boot integration
│   ├── gpu-detect.sh             # GPU detection & compatibility
│   ├── repo-manager.sh           # Repository management (*.list & *.sources)
│   ├── guest-drivers.sh          # Guest driver catalog
│   ├── vgpu-unlock.sh            # vGPU unlock support
│   └── fastapi-dls.sh            # Licensing server
├── driver_patches.json           # Patch-to-driver mapping
├── gpu_info.db                   # GPU compatibility database
├── README.md                     # Main documentation
├── CHANGELOG.md                  # Version history
├── AGENT.md                      # This file
├── old/                          # Historical versions
└── pic/                          # Documentation images
```

### Module Overview

**Week 1 (Foundation)**:
- `common.sh` - Color definitions, logging, system detection
- `config.sh` - Configuration file management

**Week 2 (Core)**:
- `driver-manager.sh` - Smart download with MD5 verification
- `kernel-manager.sh` - Kernel detection & downgrade for vGPU compatibility
- `secure-boot.sh` - Secure Boot key generation & MOK enrollment
- `gpu-detect.sh` - GPU detection via lspci & SQLite queries

**Week 3 (Advanced)**:
- `repo-manager.sh` - APT repository configuration (*.list & *.sources)
- `guest-drivers.sh` - Guest driver catalog & downloads
- `vgpu-unlock.sh` - vGPU unlock setup for consumer GPUs
- `fastapi-dls.sh` - FastAPI-DLS licensing server deployment

### Module Dependencies
```
common.sh (foundation)
    ├── config.sh
    ├── driver-manager.sh
    ├── kernel-manager.sh
    ├── secure-boot.sh
    ├── gpu-detect.sh
    ├── repo-manager.sh
    ├── guest-drivers.sh
    ├── vgpu-unlock.sh
    └── fastapi-dls.sh
```

---

## Next Steps for Development

1. **Add vGPU 20.1 support**
   - Handle ZIP format extraction
   - Add MD5 checksum verification

2. **Improve error handling**
   - Better network error messages
   - Retry logic for downloads

3. **Enhanced logging**
   - Structured log output
   - Better debug information

4. **Testing automation**
   - Unit tests for functions
   - Integration tests for workflows

---

## References

- [Official Proxmox vGPU Documentation](https://pve.proxmox.com/wiki/NVIDIA_vGPU_on_Proxmox_VE)
- [NVIDIA vGPU Documentation](https://docs.nvidia.com/vgpu/)
- [vgpu-proxmox Repository](https://github.com/vgpu-proxmox/vgpu-proxmox)
- [vgpu_unlock-rs Repository](https://github.com/vgpu-proxmox/vgpu_unlock-rs)
- [FastAPI-DLS](https://git.collinwebdesigns.de/vgpu/nvlts)

---

## Contact & Attribution

**Original Author**: wvthoog.nl  
**Major Contributors**: RocketRammer, LeonardSEO, Anomixer  
**Current Maintainer**: Community

For issues and questions, refer to the GitHub repository and official documentation.
