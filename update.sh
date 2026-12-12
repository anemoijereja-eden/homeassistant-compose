#!/bin/bash -e
# Admin script that updates and starts the homeassistant/AI system

echo "Starting update process"
CHECKPOINT=0

# -----------------------------------
# Cleanup Function
# -----------------------------------
cleanup() {
    # Use checkpoint system to determine if the script was successful. currently unused, but this allows failure-specific logic if it's ever needed.
    if [[ $CHECKPOINT -lt 5 ]]; then
        echo "Script failed during checkpoint $(($CHECKPOINT + 1))"
        echo "Deployment failed. cleaning up..."
    else
        echo "Deployment Successful! cleaning up..."
    fi

    echo "Cleaning up temporary directories"
    # The local context for the container is extracted from this repo, but the rest of it is useless to us.
    # deleting it frees up valuable space and ensures idempotency of this script.
    rm -rf retrotalk-wyoming
    echo "Cleanup complete!"
}

# --- Set Traps ---
# TRAP EXIT: Run the cleanup function when the script finishes for any reason.
trap cleanup EXIT

# -----------------------------------
# Dependency Check Function
# -----------------------------------
check_dependency() {
    local cmd="$1"
    if ! command -v "$cmd" &> /dev/null
    then
        # Log the error to stdout and exit immediately
        echo "ERROR: Required command '$cmd' not found. Please ensure your environment is configured properly" >&2
        exit 1
    fi
}

# -----------------------------------
# Execute Dependency Checks
# -----------------------------------
echo "Executing dependency checks..."
# 1. Check for Docker
check_dependency docker

# 2. Check for Git
check_dependency git
CHECKPOINT=1
echo "Checkpoint 1 passed: dependencies valid"

# ----------------------------------
# Start the updating process
# ----------------------------------
echo "Starting update process"
# Clone the retrotalk repository
git clone https://github.com/Tom-Neverwinter/retrotalk-wyoming

# remove existing context and replace with data from the repository.
rm -rf retrotalk
mv retrotalk-wyoming/retrotalk .
CHECKPOINT=2
echo "Checkpoint 2 passed: local context replaced"

# Pull all hosted containers 
docker compose pull
CHECKPOINT=3
echo "Checkpint 3 passed: containers pulled" 

# Build any containers that need it
docker compose build
CHECKPOINT=4
echo "Checkpoint 4 passed: containers built"

# commit the changes and bring the containers up
docker compose up -d
CHECKPOINT=5
echo "Checkpoint 5 passed: all containers are up."
echo "Please validate container health"
