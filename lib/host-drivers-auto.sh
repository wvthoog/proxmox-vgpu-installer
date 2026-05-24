# lib/host-drivers-auto.sh - Auto-discover and download host drivers from alist

# Find host driver in alist directory using API
find_host_driver() {
    local version="$1"
    local api_url="https://alist.homelabproject.cc/api/fs/list?path=/foxipan/vGPU/${version}"
    
    local response
    if ! response=$(curl -s "$api_url" 2>/dev/null); then
        return 1
    fi
    
    # Look for vgpu-kvm.run file first
    local driver_file=$(echo "$response" | grep -oP '"name":"[^"]*NVIDIA-Linux-x86_64-[^"]*-vgpu-kvm\.run"' | sed 's/"name":"//;s/"$//' | head -1)
    
    if [ -n "$driver_file" ]; then
        echo "https://alist.homelabproject.cc/d/foxipan/vGPU/${version}/${driver_file}"
        return 0
    fi
    
    # Fallback: look for ZIP file
    local zip_file=$(echo "$response" | grep -oP '"name":"[^"]*NVIDIA-GRID-Linux-KVM-[^"]*\.zip"' | sed 's/"name":"//;s/"$//' | head -1)
    
    if [ -n "$zip_file" ]; then
        echo "https://alist.homelabproject.cc/d/foxipan/vGPU/${version}/${zip_file}|zip"
        return 0
    fi
    
    return 1
}

# Download and extract host driver
download_host_driver() {
    local url="$1"
    local output_dir="${2:-.}"
    
    # Check if URL is ZIP format
    if [[ "$url" == *"|zip" ]]; then
        url="${url%|zip}"
        local zip_file="${url##*/}"
        local driver_file
        
        # Check if ZIP already exists and is valid
        if [ -f "$output_dir/$zip_file" ]; then
            echo -e "${YELLOW}[-]${NC} ZIP file already exists, checking validity..."
            if unzip -t "$output_dir/$zip_file" >/dev/null 2>&1; then
                echo -e "${GREEN}[+]${NC} ZIP file is valid, skipping download"
                # Extract if not already extracted
                driver_file=$(find "$output_dir" -name "*-vgpu-kvm.run" -type f 2>/dev/null | head -1)
                if [ -n "$driver_file" ]; then
                    echo "${output_dir}/$(basename "$driver_file")"
                    return 0
                fi
                # Extract if needed
                unzip -q -o "$output_dir/$zip_file" -d "$output_dir" 2>/dev/null
                driver_file=$(find "$output_dir" -name "*-vgpu-kvm.run" -type f 2>/dev/null | head -1)
                if [ -n "$driver_file" ] && [ "$(dirname "$driver_file")" != "$output_dir" ]; then
                    mv "$driver_file" "$output_dir/"
                fi
                echo "${output_dir}/$(basename "$driver_file")"
                return 0
            else
                echo -e "${YELLOW}[-]${NC} ZIP file is corrupted, re-downloading..."
                rm -f "$output_dir/$zip_file"
            fi
        fi
        
        echo -e "${YELLOW}[-]${NC} This will take a while, downloading ZIP: $zip_file"
        
        if ! wget -O "$output_dir/$zip_file" "$url"; then
            echo -e "${RED}[!]${NC} Failed to download $zip_file" >&2
            return 1
        fi
        
        echo -e "${YELLOW}[-]${NC} Extracting vgpu-kvm.run from ZIP..."
        if ! unzip -q -o "$output_dir/$zip_file" -d "$output_dir" 2>/dev/null; then
            echo -e "${RED}[!]${NC} Failed to extract ZIP" >&2
            rm -f "$output_dir/$zip_file"
            return 1
        fi
        
        # Find extracted vgpu-kvm.run in Host_Drivers subdirectory
        driver_file=$(find "$output_dir" -name "*-vgpu-kvm.run" -type f 2>/dev/null | head -1)
        if [ -z "$driver_file" ]; then
            echo -e "${RED}[!]${NC} vgpu-kvm.run not found in ZIP" >&2
            rm -f "$output_dir/$zip_file"
            return 1
        fi
        
        # Move to output directory root if in subdirectory
        if [ "$(dirname "$driver_file")" != "$output_dir" ]; then
            mv "$driver_file" "$output_dir/"
        fi
        rm -f "$output_dir/$zip_file"
        
        echo "${output_dir}/$(basename "$driver_file")"
        return 0
    else
        # Direct download
        local driver_file="${url##*/}"
        
        # Check if file already exists and is executable
        if [ -f "$output_dir/$driver_file" ]; then
            echo -e "${YELLOW}[-]${NC} Driver file already exists, checking validity..."
            if [ -x "$output_dir/$driver_file" ]; then
                echo -e "${GREEN}[+]${NC} Driver file is valid, skipping download"
                echo "$output_dir/$driver_file"
                return 0
            else
                echo -e "${YELLOW}[-]${NC} Driver file exists but not executable, re-downloading..."
                rm -f "$output_dir/$driver_file"
            fi
        fi
        
        echo -e "${YELLOW}[-]${NC} Downloading: $driver_file"
        
        if ! wget -O "$output_dir/$driver_file" "$url"; then
            echo -e "${RED}[!]${NC} Failed to download $driver_file" >&2
            return 1
        fi
        
        echo "$output_dir/$driver_file"
        return 0
    fi
}

# Module loaded indicator
module_init "host-drivers-auto.sh"
