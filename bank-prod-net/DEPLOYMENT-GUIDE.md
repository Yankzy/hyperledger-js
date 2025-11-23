# Distributed Bank Network Deployment Guide

Complete guide to deploy a real distributed Hyperledger Fabric network across two Mac machines.

## Network Overview

```
Mac1 (192.168.1.121)              Mac2 (192.168.1.138)
├── Orderer (port 7050)           └── BankB
├── Orderer CA (port 11054)           ├── Peer (port 9051)
└── BankA                             └── CA (port 8054)
    ├── Peer (port 7051)
    └── CA (port 7054)
```

**Communication**: Both machines communicate over your local network (192.168.1.x)

---

## Prerequisites

### On Both Macs

1. **Hyperledger Fabric binaries** installed in `../bin`
2. **Docker** and **Docker Compose** installed and running
3. **Same local network** (192.168.1.x)
4. **Firewall** allows connections on ports: 7050, 7051, 7054, 8054, 9051, 11054

### Verify Connectivity

```bash
# From Mac1, ping Mac2
ping 192.168.1.138

# From Mac2, ping Mac1
ping 192.168.1.121
```

---

## Part 1: Setup Mac1 (BankA + Orderer)

### Step 1.1: Update /etc/hosts

```bash
# On Mac1, add this line to /etc/hosts
sudo nano /etc/hosts

# Add:
192.168.1.138 peer0.bankb.example.com
```

### Step 1.2: Create Docker Compose File

Create `bank-prod-net/docker/docker-compose-mac1.yaml`:

```yaml
version: '2'

networks:
  bank-prod:

services:

  ca_orderer:
    image: hyperledger/fabric-ca:1.5
    environment:
      - FABRIC_CA_HOME=/etc/hyperledger/fabric-ca-server
      - FABRIC_CA_SERVER_CA_NAME=ca-orderer
      - FABRIC_CA_SERVER_TLS_ENABLED=true
      - FABRIC_CA_SERVER_PORT=11054
    ports:
      - "11054:11054"
    command: sh -c 'fabric-ca-server start -b admin:adminpw -d'
    volumes:
      - ../organizations/fabric-ca/ordererOrg:/etc/hyperledger/fabric-ca-server
    container_name: ca_orderer
    networks:
      - bank-prod

  ca_banka:
    image: hyperledger/fabric-ca:1.5
    environment:
      - FABRIC_CA_HOME=/etc/hyperledger/fabric-ca-server
      - FABRIC_CA_SERVER_CA_NAME=ca-banka
      - FABRIC_CA_SERVER_TLS_ENABLED=true
      - FABRIC_CA_SERVER_PORT=7054
    ports:
      - "7054:7054"
    command: sh -c 'fabric-ca-server start -b admin:adminpw -d'
    volumes:
      - ../organizations/fabric-ca/banka:/etc/hyperledger/fabric-ca-server
    container_name: ca_banka
    networks:
      - bank-prod

  orderer.example.com:
    container_name: orderer.example.com
    image: hyperledger/fabric-orderer:2.5
    environment:
      - FABRIC_LOGGING_SPEC=INFO
      - ORDERER_GENERAL_LISTENADDRESS=0.0.0.0
      - ORDERER_GENERAL_LISTENPORT=7050
      - ORDERER_GENERAL_GENESISMETHOD=file
      - ORDERER_GENERAL_GENESISFILE=/var/hyperledger/orderer/orderer.genesis.block
      - ORDERER_GENERAL_LOCALMSPID=OrdererMSP
      - ORDERER_GENERAL_LOCALMSPDIR=/var/hyperledger/orderer/msp
      - ORDERER_OPERATIONS_LISTENADDRESS=0.0.0.0:9443
      - ORDERER_GENERAL_TLS_ENABLED=true
      - ORDERER_GENERAL_TLS_PRIVATEKEY=/var/hyperledger/orderer/tls/server.key
      - ORDERER_GENERAL_TLS_CERTIFICATE=/var/hyperledger/orderer/tls/server.crt
      - ORDERER_GENERAL_TLS_ROOTCAS=[/var/hyperledger/orderer/tls/ca.crt]
      - ORDERER_KAFKA_TOPIC_REPLICATIONFACTOR=1
      - ORDERER_KAFKA_VERBOSE=true
      - ORDERER_GENERAL_CLUSTER_CLIENTCERTIFICATE=/var/hyperledger/orderer/tls/server.crt
      - ORDERER_GENERAL_CLUSTER_CLIENTPRIVATEKEY=/var/hyperledger/orderer/tls/server.key
      - ORDERER_GENERAL_CLUSTER_ROOTCAS=[/var/hyperledger/orderer/tls/ca.crt]
    working_dir: /opt/gopath/src/github.com/hyperledger/fabric
    command: orderer
    volumes:
        - ../system-genesis-block/genesis.block:/var/hyperledger/orderer/orderer.genesis.block
        - ../organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp:/var/hyperledger/orderer/msp
        - ../organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/:/var/hyperledger/orderer/tls
    ports:
      - 7050:7050
      - 9443:9443
    networks:
      - bank-prod

  peer0.banka.example.com:
    container_name: peer0.banka.example.com
    image: hyperledger/fabric-peer:2.5
    environment:
      - CORE_VM_ENDPOINT=unix:///host/var/run/docker.sock
      - CORE_VM_DOCKER_HOSTCONFIG_NETWORKMODE=docker_bank-prod
      - FABRIC_LOGGING_SPEC=INFO
      - CORE_PEER_TLS_ENABLED=true
      - CORE_PEER_PROFILE_ENABLED=true
      - CORE_PEER_TLS_CERT_FILE=/etc/hyperledger/fabric/tls/server.crt
      - CORE_PEER_TLS_KEY_FILE=/etc/hyperledger/fabric/tls/server.key
      - CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt
      - CORE_PEER_ID=peer0.banka.example.com
      - CORE_PEER_ADDRESS=peer0.banka.example.com:7051
      - CORE_PEER_LISTENADDRESS=0.0.0.0:7051
      - CORE_PEER_CHAINCODEADDRESS=peer0.banka.example.com:7052
      - CORE_PEER_CHAINCODELISTENADDRESS=0.0.0.0:7052
      - CORE_PEER_GOSSIP_BOOTSTRAP=peer0.banka.example.com:7051
      - CORE_PEER_GOSSIP_EXTERNALENDPOINT=192.168.1.121:7051
      - CORE_PEER_LOCALMSPID=BankAMSP
      - CORE_OPERATIONS_LISTENADDRESS=0.0.0.0:9444
    volumes:
        - /var/run/:/host/var/run/
        - ../organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp:/etc/hyperledger/fabric/msp
        - ../organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls:/etc/hyperledger/fabric/tls
    working_dir: /opt/gopath/src/github.com/hyperledger/fabric/peer
    command: peer node start
    ports:
      - 7051:7051
      - 9444:9444
    networks:
      - bank-prod
```

### Step 1.3: Create CA Server Configs

Copy CA configs from your existing `bank-net`:

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

# Copy CA configs
cp ../bank-net/organizations/fabric-ca/banka/fabric-ca-server-config.yaml organizations/fabric-ca/banka/
cp ../bank-net/organizations/fabric-ca/ordererOrg/fabric-ca-server-config.yaml organizations/fabric-ca/ordererOrg/
```

### Step 1.4: Start CAs on Mac1

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

IMAGE_TAG=1.5 docker-compose -f docker/docker-compose-mac1.yaml up -d ca_orderer ca_banka

# Verify CAs are running
docker ps
```

### Step 1.5: Enroll Identities for Mac1

Create `organizations/fabric-ca/enroll-mac1.sh`:

```bash
#!/bin/bash

export PATH=${PWD}/../../bin:$PATH
export FABRIC_CFG_PATH=${PWD}

# Wait for CAs to be ready
sleep 5

echo "Enrolling Orderer Organization"
export FABRIC_CA_CLIENT_HOME=${PWD}/../ordererOrganizations/example.com

fabric-ca-client enroll -u https://admin:adminpw@localhost:11054 --caname ca-orderer --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"

echo 'NodeOUs:
  Enable: true
  ClientOUIdentifier:
    Certificate: cacerts/localhost-11054-ca-orderer.pem
    OrganizationalUnitIdentifier: client
  PeerOUIdentifier:
    Certificate: cacerts/localhost-11054-ca-orderer.pem
    OrganizationalUnitIdentifier: peer
  AdminOUIdentifier:
    Certificate: cacerts/localhost-11054-ca-orderer.pem
    OrganizationalUnitIdentifier: admin
  OrdererOUIdentifier:
    Certificate: cacerts/localhost-11054-ca-orderer.pem
    OrganizationalUnitIdentifier: orderer' > "${PWD}/../ordererOrganizations/example.com/msp/config.yaml"

fabric-ca-client register --caname ca-orderer --id.name orderer --id.secret ordererpw --id.type orderer --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"
fabric-ca-client register --caname ca-orderer --id.name ordererAdmin --id.secret ordererAdminpw --id.type admin --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"

fabric-ca-client enroll -u https://orderer:ordererpw@localhost:11054 --caname ca-orderer -M "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/msp" --csr.hosts orderer.example.com --csr.hosts 192.168.1.121 --csr.hosts localhost --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"

cp "${PWD}/../ordererOrganizations/example.com/msp/config.yaml" "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/msp/config.yaml"

fabric-ca-client enroll -u https://orderer:ordererpw@localhost:11054 --caname ca-orderer -M "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls" --enrollment.profile tls --csr.hosts orderer.example.com --csr.hosts 192.168.1.121 --csr.hosts localhost --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"

cp "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt"
cp "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/signcerts/"* "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.crt"
cp "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/keystore/"* "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.key"

mkdir -p "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts"
cp "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

mkdir -p "${PWD}/../ordererOrganizations/example.com/msp/tlscacerts"
cp "${PWD}/../ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/../ordererOrganizations/example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

fabric-ca-client enroll -u https://ordererAdmin:ordererAdminpw@localhost:11054 --caname ca-orderer -M "${PWD}/../ordererOrganizations/example.com/users/Admin@example.com/msp" --tls.certfiles "${PWD}/ordererOrg/tls-cert.pem"

cp "${PWD}/../ordererOrganizations/example.com/msp/config.yaml" "${PWD}/../ordererOrganizations/example.com/users/Admin@example.com/msp/config.yaml"

echo "Enrolling BankA Organization"
export FABRIC_CA_CLIENT_HOME=${PWD}/../peerOrganizations/banka.example.com

fabric-ca-client enroll -u https://admin:adminpw@localhost:7054 --caname ca-banka --tls.certfiles "${PWD}/banka/tls-cert.pem"

echo 'NodeOUs:
  Enable: true
  ClientOUIdentifier:
    Certificate: cacerts/localhost-7054-ca-banka.pem
    OrganizationalUnitIdentifier: client
  PeerOUIdentifier:
    Certificate: cacerts/localhost-7054-ca-banka.pem
    OrganizationalUnitIdentifier: peer
  AdminOUIdentifier:
    Certificate: cacerts/localhost-7054-ca-banka.pem
    OrganizationalUnitIdentifier: admin
  OrdererOUIdentifier:
    Certificate: cacerts/localhost-7054-ca-banka.pem
    OrganizationalUnitIdentifier: orderer' > "${PWD}/../peerOrganizations/banka.example.com/msp/config.yaml"

fabric-ca-client register --caname ca-banka --id.name peer0 --id.secret peer0pw --id.type peer --tls.certfiles "${PWD}/banka/tls-cert.pem"
fabric-ca-client register --caname ca-banka --id.name user1 --id.secret user1pw --id.type client --tls.certfiles "${PWD}/banka/tls-cert.pem"
fabric-ca-client register --caname ca-banka --id.name bankaadmin --id.secret bankaadminpw --id.type admin --tls.certfiles "${PWD}/banka/tls-cert.pem"

fabric-ca-client enroll -u https://peer0:peer0pw@localhost:7054 --caname ca-banka -M "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp" --csr.hosts peer0.banka.example.com --csr.hosts 192.168.1.121 --csr.hosts localhost --tls.certfiles "${PWD}/banka/tls-cert.pem"

cp "${PWD}/../peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp/config.yaml"

fabric-ca-client enroll -u https://peer0:peer0pw@localhost:7054 --caname ca-banka -M "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls" --enrollment.profile tls --csr.hosts peer0.banka.example.com --csr.hosts 192.168.1.121 --csr.hosts localhost --tls.certfiles "${PWD}/banka/tls-cert.pem"

cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/ca.crt"
cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/signcerts/"* "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/server.crt"
cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/keystore/"* "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/server.key"

mkdir -p "${PWD}/../peerOrganizations/banka.example.com/msp/tlscacerts"
cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/banka.example.com/msp/tlscacerts/ca.crt"

mkdir -p "${PWD}/../peerOrganizations/banka.example.com/tlsca"
cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/banka.example.com/tlsca/tlsca.banka.example.com-cert.pem"

mkdir -p "${PWD}/../peerOrganizations/banka.example.com/ca"
cp "${PWD}/../peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp/cacerts/"* "${PWD}/../peerOrganizations/banka.example.com/ca/ca.banka.example.com-cert.pem"

fabric-ca-client enroll -u https://user1:user1pw@localhost:7054 --caname ca-banka -M "${PWD}/../peerOrganizations/banka.example.com/users/User1@banka.example.com/msp" --tls.certfiles "${PWD}/banka/tls-cert.pem"

cp "${PWD}/../peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/banka.example.com/users/User1@banka.example.com/msp/config.yaml"

fabric-ca-client enroll -u https://bankaadmin:bankaadminpw@localhost:7054 --caname ca-banka -M "${PWD}/../peerOrganizations/banka.example.com/users/Admin@banka.example.com/msp" --tls.certfiles "${PWD}/banka/tls-cert.pem"

cp "${PWD}/../peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/banka.example.com/users/Admin@banka.example.com/msp/config.yaml"

echo "✅ Mac1 enrollment complete!"
```

Make it executable and run:

```bash
chmod +x organizations/fabric-ca/enroll-mac1.sh
cd organizations/fabric-ca
./enroll-mac1.sh
```

### Step 1.6: Package Certificates for Mac2

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

# Create a package with orderer certificates that Mac2 will need
tar -czf mac2-orderer-certs.tar.gz \
  organizations/ordererOrganizations/example.com/msp \
  organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt \
  organizations/peerOrganizations/banka.example.com/msp

echo "✅ Created mac2-orderer-certs.tar.gz - transfer this to Mac2"
```

---

## Part 2: Setup Mac2 (BankB)

### Step 2.1: Create Directory Structure on Mac2

On Mac2, run:

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020"
mkdir -p bank-prod-net/{configtx,docker,scripts,organizations/{fabric-ca/bankb,peerOrganizations,ordererOrganizations,banka/contract}}
```

### Step 2.2: Transfer Files from Mac1 to Mac2

Use one of these methods:

**Method 1: SCP (if you have SSH enabled)**
```bash
# From Mac1
scp mac2-orderer-certs.tar.gz user@192.168.1.138:/path/to/bank-prod-net/
scp configtx/configtx.yaml user@192.168.1.138:/path/to/bank-prod-net/configtx/
scp -r organizations/banka/contract user@192.168.1.138:/path/to/bank-prod-net/organizations/banka/
```

**Method 2: AirDrop or USB Drive**
- Transfer `mac2-orderer-certs.tar.gz`
- Transfer `configtx/configtx.yaml`
- Transfer `organizations/banka/contract` folder

### Step 2.3: Extract Certificates on Mac2

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"
tar -xzf mac2-orderer-certs.tar.gz
```

### Step 2.4: Update /etc/hosts on Mac2

```bash
sudo nano /etc/hosts

# Add:
192.168.1.121 orderer.example.com
192.168.1.121 peer0.banka.example.com
```

### Step 2.5: Create Docker Compose for Mac2

Create `docker/docker-compose-mac2.yaml`:

```yaml
version: '2'

networks:
  bank-prod:

services:

  ca_bankb:
    image: hyperledger/fabric-ca:1.5
    environment:
      - FABRIC_CA_HOME=/etc/hyperledger/fabric-ca-server
      - FABRIC_CA_SERVER_CA_NAME=ca-bankb
      - FABRIC_CA_SERVER_TLS_ENABLED=true
      - FABRIC_CA_SERVER_PORT=8054
    ports:
      - "8054:8054"
    command: sh -c 'fabric-ca-server start -b admin:adminpw -d'
    volumes:
      - ../organizations/fabric-ca/bankb:/etc/hyperledger/fabric-ca-server
    container_name: ca_bankb
    networks:
      - bank-prod

  peer0.bankb.example.com:
    container_name: peer0.bankb.example.com
    image: hyperledger/fabric-peer:2.5
    environment:
      - CORE_VM_ENDPOINT=unix:///host/var/run/docker.sock
      - CORE_VM_DOCKER_HOSTCONFIG_NETWORKMODE=docker_bank-prod
      - FABRIC_LOGGING_SPEC=INFO
      - CORE_PEER_TLS_ENABLED=true
      - CORE_PEER_PROFILE_ENABLED=true
      - CORE_PEER_TLS_CERT_FILE=/etc/hyperledger/fabric/tls/server.crt
      - CORE_PEER_TLS_KEY_FILE=/etc/hyperledger/fabric/tls/server.key
      - CORE_PEER_TLS_ROOTCERT_FILE=/etc/hyperledger/fabric/tls/ca.crt
      - CORE_PEER_ID=peer0.bankb.example.com
      - CORE_PEER_ADDRESS=peer0.bankb.example.com:9051
      - CORE_PEER_LISTENADDRESS=0.0.0.0:9051
      - CORE_PEER_CHAINCODEADDRESS=peer0.bankb.example.com:9052
      - CORE_PEER_CHAINCODELISTENADDRESS=0.0.0.0:9052
      - CORE_PEER_GOSSIP_EXTERNALENDPOINT=192.168.1.138:9051
      - CORE_PEER_GOSSIP_BOOTSTRAP=192.168.1.121:7051
      - CORE_PEER_LOCALMSPID=BankBMSP
      - CORE_OPERATIONS_LISTENADDRESS=0.0.0.0:9445
    volumes:
        - /var/run/:/host/var/run/
        - ../organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp:/etc/hyperledger/fabric/msp
        - ../organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls:/etc/hyperledger/fabric/tls
    working_dir: /opt/gopath/src/github.com/hyperledger/fabric/peer
    command: peer node start
    ports:
      - 9051:9051
      - 9445:9445
    networks:
      - bank-prod
```

### Step 2.6: Create CA Config for BankB

Copy from Mac1 or create `organizations/fabric-ca/bankb/fabric-ca-server-config.yaml` (similar to BankA but with bankb names).

### Step 2.7: Start CA and Enroll BankB

Create `organizations/fabric-ca/enroll-mac2.sh`:

```bash
#!/bin/bash

export PATH=${PWD}/../../bin:$PATH
export FABRIC_CFG_PATH=${PWD}

# Start CA
cd ../..
IMAGE_TAG=1.5 docker-compose -f docker/docker-compose-mac2.yaml up -d ca_bankb
sleep 5

cd organizations/fabric-ca

echo "Enrolling BankB Organization"
export FABRIC_CA_CLIENT_HOME=${PWD}/../peerOrganizations/bankb.example.com

fabric-ca-client enroll -u https://admin:adminpw@localhost:8054 --caname ca-bankb --tls.certfiles "${PWD}/bankb/tls-cert.pem"

echo 'NodeOUs:
  Enable: true
  ClientOUIdentifier:
    Certificate: cacerts/localhost-8054-ca-bankb.pem
    OrganizationalUnitIdentifier: client
  PeerOUIdentifier:
    Certificate: cacerts/localhost-8054-ca-bankb.pem
    OrganizationalUnitIdentifier: peer
  AdminOUIdentifier:
    Certificate: cacerts/localhost-8054-ca-bankb.pem
    OrganizationalUnitIdentifier: admin
  OrdererOUIdentifier:
    Certificate: cacerts/localhost-8054-ca-bankb.pem
    OrganizationalUnitIdentifier: orderer' > "${PWD}/../peerOrganizations/bankb.example.com/msp/config.yaml"

fabric-ca-client register --caname ca-bankb --id.name peer0 --id.secret peer0pw --id.type peer --tls.certfiles "${PWD}/bankb/tls-cert.pem"
fabric-ca-client register --caname ca-bankb --id.name user1 --id.secret user1pw --id.type client --tls.certfiles "${PWD}/bankb/tls-cert.pem"
fabric-ca-client register --caname ca-bankb --id.name bankbadmin --id.secret bankbadminpw --id.type admin --tls.certfiles "${PWD}/bankb/tls-cert.pem"

fabric-ca-client enroll -u https://peer0:peer0pw@localhost:8054 --caname ca-bankb -M "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp" --csr.hosts peer0.bankb.example.com --csr.hosts 192.168.1.138 --csr.hosts localhost --tls.certfiles "${PWD}/bankb/tls-cert.pem"

cp "${PWD}/../peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp/config.yaml"

fabric-ca-client enroll -u https://peer0:peer0pw@localhost:8054 --caname ca-bankb -M "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls" --enrollment.profile tls --csr.hosts peer0.bankb.example.com --csr.hosts 192.168.1.138 --csr.hosts localhost --tls.certfiles "${PWD}/bankb/tls-cert.pem"

cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/ca.crt"
cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/signcerts/"* "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/server.crt"
cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/keystore/"* "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/server.key"

mkdir -p "${PWD}/../peerOrganizations/bankb.example.com/msp/tlscacerts"
cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/bankb.example.com/msp/tlscacerts/ca.crt"

mkdir -p "${PWD}/../peerOrganizations/bankb.example.com/tlsca"
cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/../peerOrganizations/bankb.example.com/tlsca/tlsca.bankb.example.com-cert.pem"

mkdir -p "${PWD}/../peerOrganizations/bankb.example.com/ca"
cp "${PWD}/../peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp/cacerts/"* "${PWD}/../peerOrganizations/bankb.example.com/ca/ca.bankb.example.com-cert.pem"

fabric-ca-client enroll -u https://user1:user1pw@localhost:8054 --caname ca-bankb -M "${PWD}/../peerOrganizations/bankb.example.com/users/User1@bankb.example.com/msp" --tls.certfiles "${PWD}/bankb/tls-cert.pem"

cp "${PWD}/../peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/bankb.example.com/users/User1@bankb.example.com/msp/config.yaml"

fabric-ca-client enroll -u https://bankbadmin:bankbadminpw@localhost:8054 --caname ca-bankb -M "${PWD}/../peerOrganizations/bankb.example.com/users/Admin@bankb.example.com/msp" --tls.certfiles "${PWD}/bankb/tls-cert.pem"

cp "${PWD}/../peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/../peerOrganizations/bankb.example.com/users/Admin@bankb.example.com/msp/config.yaml"

echo "✅ Mac2 enrollment complete!"
```

Run it:

```bash
chmod +x organizations/fabric-ca/enroll-mac2.sh
cd organizations/fabric-ca
./enroll-mac2.sh
```

### Step 2.8: Package BankB Certificates for Mac1

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

tar -czf mac1-bankb-certs.tar.gz \
  organizations/peerOrganizations/bankb.example.com/msp

echo "✅ Transfer mac1-bankb-certs.tar.gz back to Mac1"
```

---

## Part 3: Complete Mac1 Setup

### Step 3.1: Import BankB Certificates on Mac1

Transfer `mac1-bankb-certs.tar.gz` from Mac2 to Mac1, then:

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"
tar -xzf mac1-bankb-certs.tar.gz
```

### Step 3.2: Generate Genesis Block on Mac1

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

export PATH=${PWD}/../bin:$PATH
export FABRIC_CFG_PATH=${PWD}/configtx

mkdir -p system-genesis-block

configtxgen -profile TwoOrgOrdererGenesis -channelID system-channel -outputBlock ./system-genesis-block/genesis.block
```

### Step 3.3: Start Orderer and BankA Peer on Mac1

```bash
docker-compose -f docker/docker-compose-mac1.yaml up -d orderer.example.com peer0.banka.example.com

# Verify
docker ps
docker logs orderer.example.com
docker logs peer0.banka.example.com
```

---

## Part 4: Start Mac2 Peer

### Step 4.1: Start BankB Peer on Mac2

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

docker-compose -f docker/docker-compose-mac2.yaml up -d peer0.bankb.example.com

# Verify
docker ps
docker logs peer0.bankb.example.com
```

### Step 4.2: Verify Network Connectivity

From Mac2, test connection to orderer:

```bash
nc -zv 192.168.1.121 7050
# Should show: Connection to 192.168.1.121 port 7050 [tcp/*] succeeded!
```

---

## Part 5: Create Channel and Deploy Chaincode

This will be done from **Mac1** (which has the orderer).

### Step 5.1: Create Channel Script

Create `scripts/createChannel.sh` on Mac1 (copy and adapt from bank-net, updating for 2 orgs and IP addresses).

### Step 5.2: Create Channel

```bash
cd "/Users/Yankz/programming/hyperledger-fabric/HF Dev Final Lab- Updated on August 21 2020/bank-prod-net"

export PATH=${PWD}/../bin:$PATH
export FABRIC_CFG_PATH=${PWD}/configtx

# Generate channel transaction
configtxgen -profile TwoOrgChannel -outputCreateChannelTx ./channel-artifacts/bankchannel.tx -channelID bankchannel

# Create channel (from Mac1)
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="BankAMSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/banka.example.com/users/Admin@banka.example.com/msp
export CORE_PEER_ADDRESS=localhost:7051

peer channel create -o localhost:7050 -c bankchannel --ordererTLSHostnameOverride orderer.example.com -f ./channel-artifacts/bankchannel.tx --outputBlock ./channel-artifacts/bankchannel.block --tls --cafile "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"
```

### Step 5.3: Join BankA Peer (Mac1)

```bash
peer channel join -b ./channel-artifacts/bankchannel.block
```

### Step 5.4: Join BankB Peer (Mac2)

Transfer `channel-artifacts/bankchannel.block` to Mac2, then on Mac2:

```bash
export CORE_PEER_TLS_ENABLED=true
export CORE_PEER_LOCALMSPID="BankBMSP"
export CORE_PEER_TLS_ROOTCERT_FILE=${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/ca.crt
export CORE_PEER_MSPCONFIGPATH=${PWD}/organizations/peerOrganizations/bankb.example.com/users/Admin@bankb.example.com/msp
export CORE_PEER_ADDRESS=localhost:9051

peer channel join -b ./channel-artifacts/bankchannel.block
```

### Step 5.5: Deploy Chaincode

Package, install on both peers, approve from both orgs, and commit (similar to single-machine deployment but with remote peer addresses).

---

## Troubleshooting

### Common Issues

**1. Cannot connect between machines**
```bash
# Check firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate

# Test ports
nc -zv 192.168.1.121 7050
nc -zv 192.168.1.138 9051
```

**2. TLS handshake errors**
- Ensure CSR hosts include IP addresses
- Check /etc/hosts entries
- Verify certificates include correct hostnames

**3. Orderer not accessible from Mac2**
- Check orderer logs: `docker logs orderer.example.com`
- Verify LISTENADDRESS is `0.0.0.0`
- Check network connectivity

**4. Peer cannot connect to orderer**
- Verify /etc/hosts on Mac2
- Check orderer TLS certificates
- Ensure orderer is running

### Useful Commands

```bash
# View logs
docker logs -f orderer.example.com
docker logs -f peer0.banka.example.com
docker logs -f peer0.bankb.example.com

# Check network
docker network inspect docker_bank-prod

# Restart components
docker-compose -f docker/docker-compose-mac1.yaml restart
docker-compose -f docker/docker-compose-mac2.yaml restart
```

---

## Success Criteria

✅ All containers running on both Macs  
✅ Peers can connect to orderer  
✅ Channel created successfully  
✅ Both peers joined channel  
✅ Chaincode deployed and committed  
✅ Transactions work across machines  

---

## Next Steps

1. **Test Transactions**: Issue tokens, transfer, query from both machines
2. **Monitor Performance**: Observe network latency
3. **Test Failures**: Stop a peer, see network resilience
4. **Add More Peers**: Scale each organization
5. **Production Hardening**: Secure CAs, use proper certificates, enable monitoring

This is a real distributed blockchain network! 🎉
