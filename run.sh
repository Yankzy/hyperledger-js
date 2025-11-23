#!/bin/zsh
# ============================================================================
# Hyperledger Fabric - Pharma Ledger Network Commands
# ============================================================================

# ----------------------------------------------------------------------------
# INITIAL SETUP
# ----------------------------------------------------------------------------

# Make the Fabric loader script executable
chmod 777 loadFabric.sh

# Load Hyperledger Fabric binaries and Docker images
./loadFabric.sh

# Navigate to the pharma ledger network directory
cd pharma-ledger-network

# ----------------------------------------------------------------------------
# CRYPTOGRAPHIC MATERIAL GENERATION
# ----------------------------------------------------------------------------

# Generate cryptographic material (certificates and keys) for all organizations
./cryptogen.sh

# ----------------------------------------------------------------------------
# GENESIS BLOCK & CHANNEL CONFIGURATION
# ----------------------------------------------------------------------------

# Set the Fabric configuration path
export FABRIC_CFG_PATH=${PWD}/configtx

# Add Fabric binaries to PATH
export PATH=${PWD}/../bin:$PATH

# Generate the genesis block for the ordering service
configtxgen -profile PharmaLedgerOrdererGenesis -channelID system-channel -outputBlock ./system-genesis-block/genesis.block

# ----------------------------------------------------------------------------
# NETWORK LIFECYCLE MANAGEMENT
# ----------------------------------------------------------------------------

# Bring up the network (start all Docker containers)
./net-pln.sh up

# Monitor network status with live logs
# ./net-pln.sh monitor-up

# Create the application channel
./net-pln.sh createChannel

# Deploy the smart contract (chaincode)
./net-pln.sh deploySmartContract

# Deploy smart contract with specific version
# ./net-pln.sh deploySmartContract -v 3

# Bring down the network (stop and remove all containers)
# ./net-pln.sh down

# Bring up network and create channel in one command
# ./net-pln.sh up createChannel

# ----------------------------------------------------------------------------
# DOCKER CONTAINER MANAGEMENT
# ----------------------------------------------------------------------------

# List all running Docker containers
docker ps -a

# View logs for a specific container (replace with actual container ID)
# docker logs <container_id>

# ----------------------------------------------------------------------------
# SMART CONTRACT TESTING - EQUIPMENT LIFECYCLE
# ----------------------------------------------------------------------------

# Step 1: Create new equipment at manufacturer
./scripts/invokeContract.sh equipment "Pfizer" "EQ001" "Vaccine Refrigerator" "Pfizer Manufacturing"

# Step 2: Query to verify equipment creation
./scripts/invokeContract.sh query "EQ001"

# Step 3: Distribute equipment to wholesaler
./scripts/invokeContract.sh wholesaler "EQ001" "MedSupply Wholesaler"

# Step 4: Query to verify wholesaler received equipment
./scripts/invokeContract.sh query "EQ001"

# Step 5: Transfer equipment to pharmacy
./scripts/invokeContract.sh pharmacy "EQ001" "CVS Pharmacy"

# Step 6: Query to verify pharmacy received equipment
./scripts/invokeContract.sh query "EQ001"

# Step 7: View complete transaction history for the equipment
./scripts/invokeContract.sh queryHistory "EQ001"
