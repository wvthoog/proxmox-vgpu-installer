# Changelog

All notable changes to this project will be documented in this file.

## [1.8] - 2026-01-16

### Fixed - Critical Bash Syntax Issues

- **CRITICAL FIX**: Moved 5 inline function definitions out of case statement to top level
  - Functions cannot be defined inside case statements in bash
  - Moved `contains_version()`, `kernel_version_compare()`, `query_gpu_info()`, `update_grub()`, `confirm_action()` to top of script
  - This fixes the "local: can only be used in a function" error at line 1965
  - All functions now properly defined at script top level before main execution

### Improved - Repository Management (Issue #13)

- **Trixie Repository Handling**: Avoid duplicate repository warnings by consolidating into single files
  - For Trixie (Debian 13): Add no-subscription entries to existing `pve-enterprise.sources` and `ceph.sources`
  - Enterprise repositories preserved but disabled with `Enabled: false`
  - Automatically removes standalone `-no-subscription.sources` and `proxmox.sources` files if they exist
  - Prevents APT warnings: "Target Packages is configured multiple times"
  - Each repository source now in a single file (enterprise disabled + no-subscription enabled)
  - Older Proxmox versions (7/8) continue using legacy *.list format
  - New function: `add_nosubscription_to_sources()` for appending to existing *.sources files

### Added - Phase 2 Complete: Full Modularization (10 Modules, ~2000 Lines)

#### Week 3: Advanced Functionality Modules

- Created `lib/repo-manager.sh` - APT repository management (~170 lines, 8 functions)
  - `detect_os_codename()` - Detect Debian codename
  - `is_trixie_or_newer()` - Check for *.sources format support
  - `create_legacy_list_repo()` - Create *.list format repositories
  - `create_sources_repo()` - Create *.sources format repositories
  - `disable_enterprise_repo()` - Disable enterprise repositories
  - `configure_proxmox_repos()` - Main repository configuration
  - `repo_file_exists()` / `remove_repo()` - Repository management

- Created `lib/guest-drivers.sh` - Guest driver management (~250 lines, 9 functions)
  - `register_guest_driver()` - Register guest drivers in catalog
  - `resolve_guest_driver_links()` - Resolve driver URLs by branch/version
  - `download_guest_driver_asset()` - Download guest drivers
  - `prompt_guest_driver_downloads()` - Interactive download prompts
  - `list_guest_drivers()` / `get_guest_driver_info()` - Driver information

- Created `lib/vgpu-unlock.sh` - vGPU unlock setup (~200 lines, 12 functions)
  - `download_vgpu_proxmox()` - Clone vgpu-proxmox repository
  - `download_vgpu_unlock_rs()` - Clone vgpu_unlock-rs repository
  - `ensure_rust_installed()` - Install Rust compiler
  - `compile_vgpu_unlock()` - Compile vgpu_unlock-rs
  - `configure_vgpu_unlock_services()` - Setup systemd services
  - `setup_vgpu_unlock()` - Complete vGPU unlock setup
  - `remove_vgpu_unlock()` / `remove_vgpu_proxmox()` - Cleanup functions
  - Status and check functions

- Created `lib/fastapi-dls.sh` - FastAPI-DLS licensing (~300 lines, 11 functions)
  - `detect_primary_ip()` - Detect host IP address
  - `install_docker()` - Install Docker and Docker Compose
  - `prepare_fastapi_dls()` - Pull image and generate certificates
  - `generate_docker_compose()` - Create docker-compose.yml
  - `generate_license_scripts()` - Create Linux/Windows license scripts
  - `setup_fastapi_dls()` - Complete FastAPI-DLS setup
  - `remove_fastapi_dls()` - Remove FastAPI-DLS
  - Health check and status functions

#### Documentation Updates

- Updated `lib/README.md` with all 10 modules
  - Comprehensive usage examples for each module
  - Complete module dependency diagram
  - Version history
- Created `MODULARIZATION_COMPLETE.md` - Final completion summary
- Updated `CURRENT_STATUS.md` - Project status

### Changed

- Main script now loads all 10 modules on startup
- Total modularized code: ~2000 lines, ~100 functions
- All modules integrated and tested

### Summary

**Complete Modularization Achievement:**
- **10 modules** covering all major functionality
- **~2000 lines** of organized, maintainable code
- **~100 functions** with clear responsibilities
- **100% backward compatibility** maintained
- **All Phase 1 issues** addressed in modules

**Module Breakdown:**
- Week 1 (Foundation): 2 modules, ~300 lines
- Week 2 (Core): 4 modules, ~950 lines
- Week 3 (Advanced): 4 modules, ~920 lines

**Total**: 10 modules, ~2170 lines, ~100 functions

### Added - Phase 2 Week 2: Core Functionality Modules

#### New Core Modules
- Created `lib/driver-manager.sh` - Driver management (~250 lines, 15 functions)
  - `download_driver_file()` - Download with mega.nz and HTTP/HTTPS support
  - `register_driver()` - Driver registration in global arrays
  - `verify_driver_md5()` - MD5 checksum verification
  - `smart_download_driver()` - Smart download with caching (v1.72+)
  - `get_driver_install_args()` - Version-specific install arguments
  - `list_drivers()` - List all registered drivers
  - Driver info getters (filename, URL, MD5, patch)

- Created `lib/kernel-manager.sh` - Kernel management (~200 lines, 15 functions)
  - `is_kernel_617_or_higher()` - Kernel version detection
  - `ensure_kernel_headers()` - Header installation with fallbacks
  - `downgrade_kernel_for_vgpu()` - Kernel 6.14 downgrade (v1.75)
  - `check_kernel_compatibility()` - vGPU unlock compatibility check
  - `pin_kernel()` / `unpin_kernel()` - Kernel pinning management
  - `install_kernel()` - Specific kernel installation
  - `cleanup_old_kernels()` - Old kernel cleanup
  - `ensure_dkms()` - DKMS installation

- Created `lib/secure-boot.sh` - Secure Boot management (~220 lines, 13 functions)
  - `secure_boot_enabled()` - Secure Boot detection
  - `secure_boot_key_enrolled()` - MOK enrollment check
  - `generate_secure_boot_keys()` - RSA 4096 key generation
  - `prepare_secure_boot_enrollment()` - MOK enrollment preparation
  - `secure_boot_precheck()` - Enhanced precheck (Issue #14)
  - `build_secure_boot_flags()` - Driver installation flags
  - `verify_secure_boot_cert()` - Certificate verification
  - `backup_secure_boot_keys()` - Key backup

- Created `lib/gpu-detect.sh` - GPU detection (~280 lines, 14 functions)
  - `query_gpu_info()` - Database queries
  - `parse_gpu_info()` - Query result parsing
  - `detect_nvidia_gpus()` - NVIDIA GPU detection
  - `count_nvidia_gpus()` - GPU counting
  - `extract_device_id()` / `extract_pci_id()` - ID extraction
  - `detect_single_gpu()` - Single GPU detection
  - `detect_multiple_gpus()` - Multi-GPU detection and selection
  - `detect_gpus()` - Main detection function
  - `check_gpu_database()` - Database verification

#### Documentation
- Updated `lib/README.md` with Week 2 modules
  - Comprehensive usage examples
  - Module dependency diagram
  - Version history
- Created `PHASE2_WEEK2_COMPLETE.md` - Week 2 completion summary

### Changed
- Main script now loads all Week 2 modules on startup
- Integrated 4 new core functionality modules
- Total modularized code: ~950 lines, 57 functions

### Backward Compatibility
- ✅ All function signatures unchanged
- ✅ Global variable names preserved
- ✅ config.txt format unchanged
- ✅ gpu_info.db structure unchanged
- ✅ driver_patches.json format unchanged
- ✅ All command-line arguments work
- ✅ Two-step installation process intact

### Technical Notes
- All modules follow consistent error handling patterns
- Functions return 0 for success, 1 for failure
- Comprehensive logging using lib/common.sh functions
- Independent testability for each module
- Minimal side effects in module functions

---

### Added - Phase 2 Week 1: Modularization Begins

#### New Library Structure
- Created `lib/` directory for modular code organization
- Added `lib/common.sh` - Common functions and utilities
  - Color definitions
  - Logging functions (log_info, log_warn, log_error, log_debug, log_question)
  - Utility functions (command_exists, file_readable, dir_writable, etc.)
  - System detection functions (get_cpu_vendor, check_iommu_enabled, etc.)
  - Helper functions (backup_file, ensure_directory, confirm_action, etc.)
- Added `lib/config.sh` - Configuration management
  - Wraps config.txt operations
  - Functions: set_config_value, get_config_value, remove_config_key
  - State management: save_state, load_config, validate_config
  - Backup/restore: backup_config, restore_config

#### Testing Infrastructure
- Created `tests/` directory
- Added `tests/test-modules.sh` - Module testing script

### Changed
- Updated SCRIPT_VERSION to 1.8
- Main script now loads library modules on startup
- Maintains full backward compatibility with v1.75

### Backward Compatibility
- ✅ All existing functions preserved
- ✅ config.txt format unchanged
- ✅ All command-line arguments work
- ✅ Two-step installation process intact
- ✅ All menu options functional

### Technical Notes
- Library modules use `module_init` for load verification
- Logging functions wrap existing `echo -e` patterns
- Config functions maintain original behavior
- No breaking changes to existing functionality

---

## [Unreleased] - 2026-01-16

### Fixed - Quick Fixes (Phase 1)

#### Issue #14 - Secure Boot Warning
- Added clear warnings about Secure Boot requirements
- Improved MOK enrollment instructions with step-by-step guidance
- Added informative messages about "bad shim signature" prevention

#### Issue #13 - Uninstall Driver Cleanup
- Enhanced cleanup option (menu option 3) with better error handling
- Added DKMS module cleanup when nvidia-uninstall fails
- Added kernel sources cleanup option
- Improved systemd service cleanup
- Added informative messages about cleanup process

#### Issue #12 - APT Dist-Upgrade Verbosity
- Added detailed information about what APT Dist-Upgrade does
- Added time estimate warning
- Improved progress visibility
- Added warning about skipping upgrade consequences

#### Issue #8 - SR-IOV Service Failure
- Added check for SR-IOV service existence before enabling
- Changed from fatal error to warning when SR-IOV fails
- Script now continues installation even if SR-IOV is unavailable
- Added informative message when service is not available

#### Issue #7 - Header Files Installation
- Improved kernel header installation with better error handling
- Added fallback mechanisms for header installation
- Added informative messages about current kernel version
- Better handling of missing packages

### Code Quality Improvements
- Removed duplicate `print_guest_driver_guidance()` function definition
- Added more informative messages throughout the script
- Improved error handling in multiple sections
- Added `[i]` info messages for better user guidance

### Next Steps (Phase 2 - Refactoring)
- [ ] Modularize script into separate library files
- [ ] Extract driver data to JSON configuration files
- [ ] Create unified error handling system
- [ ] Add comprehensive logging system
- [ ] Improve code documentation

---

## Version History

### [1.75] - Previous Release
- See git history for previous changes
