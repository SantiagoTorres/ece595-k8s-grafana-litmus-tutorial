#!/bin/bash

# You need to have Docker, kubectl, KIND, Helm, litmusctl installed for this tutorial.
# I am providing this script to install them for you, in theory.
# Yet, I did not test this script since I have already installed them with my package manager.

# If no sudo, exit
if [ "$(id -u)" -ne 0 ]; then
    echo "This script requires sudo privileges. Please run as root or with sudo."
    exit 1
fi

# Install Docker with script
curl -fsSL https://get.docker.com -o install-docker.sh
sudo sh install-docker.sh
rm install-docker.sh
# Add the current user to the docker group -- only needed for Linux
# This allows running Docker commands without sudo
if [ "$(uname)" = "Linux" ]; then
    if ! getent group docker > /dev/null; then
        sudo groupadd docker
    fi
    sudo usermod -aG docker $USER
fi
# Start Docker service
if [ "$(uname)" = "Linux" ]; then
    sudo systemctl start docker
    sudo systemctl enable docker
elif [ "$(uname)" = "Darwin" ]; then
    open -a Docker
    # Wait for Docker to start
    while ! docker info > /dev/null 2>&1; do
        sleep 1
    done
fi

# Install kubectl
curl -LO "https://dl.k8s.io/release/stable.txt"
curl -LO "https://dl.k8s.io/release/$(cat stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# Install KIND (Kubernetes IN Docker)
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.18.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/

# Install Helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

echo "You need to install litmusctl manually. Version should be 0.9.0 specifically."
echo "1) Download tar.gz from https://github.com/litmuschaos/litmusctl/releases/tag/v0.9.0 based on your OS."
echo "2) Extract the tar.gz file."
echo "3) Move the litmusctl binary to /usr/local/bin/ with sudo mv litmusctl /usr/local/bin/."
echo "4) Make it executable with sudo chmod +x /usr/local/bin/litmusctl."
