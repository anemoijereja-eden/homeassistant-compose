#!/bin/bash -e
# Admin script that updates and starts the homeassistant/AI system

echo "Starting update process"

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
echo "Checkpoint 2 passed: local context replaced"

# Pull all hosted containers 
docker compose pull

# delete the downloaded repository's leftovers
rm -rf retrotalk-wyoming
echo "Checkpint 3 passed: containers pulled, context cleaned up" 

# Build any containers that need it
docker compose build

# commit the changes and bring the containers up
docker compose up -d
echo "Script complete. all containers are up."
echo "Please validate container health"
