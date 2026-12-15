
#!/usr/bin/env bash

# DockWasher - Docker Data Cleaner
# Permanently removes Docker resources from the selected Docker daemon.

set -uo pipefail

# Global cleanup status
FAILED=0

# --------------------------------------
# Docker availability check
# --------------------------------------
checkdocker() 
{
    if ! command -v docker >/dev/null 2>&1;
    then
        echo "Error: Docker is not installed or not in PATH."
        return 1
    fi

    if ! docker info >/dev/null 2>&1; 
    then
        echo "Error: Docker daemon is unavailable."
        echo "Please ensure Docker is running and accessible."
        return 1
    fi
}

# --------------------------------------
# Display Docker environment
# --------------------------------------
warnshow() 
{
    # Define `context`
    local context
    context=$(docker context show 2>/dev/null || echo "unknown")

    echo
    echo "======================================"
    echo "       DOCKWASHER - WARNING"
    echo "======================================"
    echo
    echo "Docker context: $context"
    echo
    echo "This operation will permanently delete:"
    echo "  - All containers"
    echo "  - All Docker images"
    echo "  - All Docker volumes"
    echo "  - All user-defined networks"
    echo "  - Docker build cache"
    echo
    echo "WARNING: This operation is irreversible!"
    echo
}

# --------------------------------------
# Confirmation prompt
# --------------------------------------
cleanconfirm() 
{
    # Define `confirm`
    local confirm
    read -r -p "Are you sure? (y/N): " confirm

    if [[ "$confirm" != "y" ]]; 
    then
        echo "Aborted."
        return 1
    fi
}

# --------------------------------------
# Cleanup helper
# --------------------------------------
cleanstep() 
{
    # Define `description`
    local description="$1"
    shift

    echo
    echo "$description"

    if "$@"; 
    then
        echo "Done."
    else
        echo "Error: Cleanup step failed!"
        FAILED=1
    fi
}

# --------------------------------------
# Stop running containers
# --------------------------------------
stopcontainers() 
{
    # Define `containers`
    local containers=()
    mapfile -t containers < <(docker ps -q)

    if ((${#containers[@]})); 
    then
        docker stop "${containers[@]}"
    else
        echo "No running containers found."
    fi
}

# --------------------------------------
# Remove all containers
# --------------------------------------
removecontainers() 
{
    # Define `containers`
    local containers=()
    mapfile -t containers < <(docker ps -aq)

    if ((${#containers[@]})); 
    then
        docker rm -f "${containers[@]}"
    else
        echo "No containers found."
    fi
}

# --------------------------------------
# Remove all images
# --------------------------------------
removeimages() 
{
    # Define `images`
    local images=()
    mapfile -t images < <(
        docker image ls -aq --no-trunc | sort -u
    )

    if ((${#images[@]})); 
    then
        docker image rm -f "${images[@]}"
    else
        echo "No images found."
    fi
}

# --------------------------------------
# Remove all volumes
# --------------------------------------
removevolumes() 
{
    # Define `volumes`
    local volumes=()
    mapfile -t volumes < <(docker volume ls -q)

    if ((${#volumes[@]})); 
    then
        docker volume rm -f "${volumes[@]}"
    else
        echo "No volumes found."
    fi
}

# --------------------------------------
# Remove user-defined networks
# --------------------------------------
removenetworks() 
{
    # Define `networks`
    local networks=()

    # Define `network`
    local network

    mapfile -t networks < <(
        docker network ls --format '{{.Name}}'
    )

    for network in "${networks[@]}"; 
    do
        case "$network" in
            bridge|host|none)
                continue
                ;;
        esac

        if ! docker network rm "$network"; 
        then
            echo "Failed to remove network: $network"
            return 1
        fi
    done
    echo "User-defined networks processed."
}

# --------------------------------------
# Remove Docker build cache
# --------------------------------------
removecache() 
{
    docker builder prune -a -f
}

# --------------------------------------
# Run Docker system prune
# --------------------------------------
systemprune() 
{
    docker system prune -a --volumes -f
}

# --------------------------------------
# Final cleanup report
# --------------------------------------
reportshow() 
{
    echo
    echo "======================================"

    if ((FAILED == 0)); 
    then
        echo "Docker cleanup completed successfully!"
    else
        echo "Docker cleanup completed with errors."
        echo "Please inspect the output above."
    fi

    echo "======================================"
    echo
}

# --------------------------------------
# Main execution
# --------------------------------------
dockwasher() 
{
    if ! checkdocker; 
    then
        return 1
    fi

    warnshow
    if ! cleanconfirm; 
    then
        return 1
    fi

    echo
    echo "Starting Docker cleanup..."
    cleanstep "Stopping running containers..." stopcontainers
    cleanstep "Removing all containers..." removecontainers
    cleanstep "Removing all images..." removeimages
    cleanstep "Removing all volumes..." removevolumes
    cleanstep "Removing user-defined networks..." removenetworks
    cleanstep "Removing Docker build cache..." removecache
    cleanstep "Running final Docker system prune..." systemprune
    reportshow
    sleep 2

    return "$FAILED"
}

# --------------------------------------
# Main entry point
# --------------------------------------
main() 
{
    dockwasher
}

main "$@"
