#!/bin/bash
#
# Copyright IBM Corp All Rights Reserved
#
# SPDX-License-Identifier: Apache-2.0
#

function createBankA() {
  echo "Enrolling the CA admin for BankA"
  mkdir -p organizations/peerOrganizations/banka.example.com/

  export FABRIC_CA_CLIENT_HOME=${PWD}/organizations/peerOrganizations/banka.example.com/

  set -x
  fabric-ca-client enroll -u https://admin:adminpw@localhost:7054 --caname ca-banka --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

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
    OrganizationalUnitIdentifier: orderer' > "${PWD}/organizations/peerOrganizations/banka.example.com/msp/config.yaml"

  echo "Registering peer0"
  set -x
  fabric-ca-client register --caname ca-banka --id.name peer0 --id.secret peer0pw --id.type peer --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering user"
  set -x
  fabric-ca-client register --caname ca-banka --id.name user1 --id.secret user1pw --id.type client --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering the org admin"
  set -x
  fabric-ca-client register --caname ca-banka --id.name bankaadmin --id.secret bankaadminpw --id.type admin --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Generating the peer0 msp"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:7054 --caname ca-banka -M "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp" --csr.hosts peer0.banka.example.com --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp/config.yaml"

  echo "Generating the peer0-tls certificates"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:7054 --caname ca-banka -M "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls" --enrollment.profile tls --csr.hosts peer0.banka.example.com --csr.hosts localhost --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/ca.crt"
  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/signcerts/"* "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/server.crt"
  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/keystore/"* "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/server.key"

  mkdir -p "${PWD}/organizations/peerOrganizations/banka.example.com/msp/tlscacerts"
  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/banka.example.com/msp/tlscacerts/ca.crt"

  mkdir -p "${PWD}/organizations/peerOrganizations/banka.example.com/tlsca"
  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/banka.example.com/tlsca/tlsca.banka.example.com-cert.pem"

  mkdir -p "${PWD}/organizations/peerOrganizations/banka.example.com/ca"
  cp "${PWD}/organizations/peerOrganizations/banka.example.com/peers/peer0.banka.example.com/msp/cacerts/"* "${PWD}/organizations/peerOrganizations/banka.example.com/ca/ca.banka.example.com-cert.pem"

  echo "Generating the user msp"
  set -x
  fabric-ca-client enroll -u https://user1:user1pw@localhost:7054 --caname ca-banka -M "${PWD}/organizations/peerOrganizations/banka.example.com/users/User1@banka.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/banka.example.com/users/User1@banka.example.com/msp/config.yaml"

  echo "Generating the org admin msp"
  set -x
  fabric-ca-client enroll -u https://bankaadmin:bankaadminpw@localhost:7054 --caname ca-banka -M "${PWD}/organizations/peerOrganizations/banka.example.com/users/Admin@banka.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/banka/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/banka.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/banka.example.com/users/Admin@banka.example.com/msp/config.yaml"
}

function createBankB() {
  echo "Enrolling the CA admin for BankB"
  mkdir -p organizations/peerOrganizations/bankb.example.com/

  export FABRIC_CA_CLIENT_HOME=${PWD}/organizations/peerOrganizations/bankb.example.com/

  set -x
  fabric-ca-client enroll -u https://admin:adminpw@localhost:8054 --caname ca-bankb --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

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
    OrganizationalUnitIdentifier: orderer' > "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/config.yaml"

  echo "Registering peer0"
  set -x
  fabric-ca-client register --caname ca-bankb --id.name peer0 --id.secret peer0pw --id.type peer --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering user"
  set -x
  fabric-ca-client register --caname ca-bankb --id.name user1 --id.secret user1pw --id.type client --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering the org admin"
  set -x
  fabric-ca-client register --caname ca-bankb --id.name bankbadmin --id.secret bankbadminpw --id.type admin --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Generating the peer0 msp"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:8054 --caname ca-bankb -M "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp" --csr.hosts peer0.bankb.example.com --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp/config.yaml"

  echo "Generating the peer0-tls certificates"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:8054 --caname ca-bankb -M "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls" --enrollment.profile tls --csr.hosts peer0.bankb.example.com --csr.hosts localhost --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/ca.crt"
  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/signcerts/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/server.crt"
  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/keystore/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/server.key"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/tlscacerts"
  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/tlscacerts/ca.crt"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankb.example.com/tlsca"
  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/tlsca/tlsca.bankb.example.com-cert.pem"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankb.example.com/ca"
  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/peers/peer0.bankb.example.com/msp/cacerts/"* "${PWD}/organizations/peerOrganizations/bankb.example.com/ca/ca.bankb.example.com-cert.pem"

  echo "Generating the user msp"
  set -x
  fabric-ca-client enroll -u https://user1:user1pw@localhost:8054 --caname ca-bankb -M "${PWD}/organizations/peerOrganizations/bankb.example.com/users/User1@bankb.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankb.example.com/users/User1@bankb.example.com/msp/config.yaml"

  echo "Generating the org admin msp"
  set -x
  fabric-ca-client enroll -u https://bankbadmin:bankbadminpw@localhost:8054 --caname ca-bankb -M "${PWD}/organizations/peerOrganizations/bankb.example.com/users/Admin@bankb.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/bankb/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankb.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankb.example.com/users/Admin@bankb.example.com/msp/config.yaml"
}

function createBankC() {
  echo "Enrolling the CA admin for BankC"
  mkdir -p organizations/peerOrganizations/bankc.example.com/

  export FABRIC_CA_CLIENT_HOME=${PWD}/organizations/peerOrganizations/bankc.example.com/

  set -x
  fabric-ca-client enroll -u https://admin:adminpw@localhost:9054 --caname ca-bankc --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo 'NodeOUs:
  Enable: true
  ClientOUIdentifier:
    Certificate: cacerts/localhost-9054-ca-bankc.pem
    OrganizationalUnitIdentifier: client
  PeerOUIdentifier:
    Certificate: cacerts/localhost-9054-ca-bankc.pem
    OrganizationalUnitIdentifier: peer
  AdminOUIdentifier:
    Certificate: cacerts/localhost-9054-ca-bankc.pem
    OrganizationalUnitIdentifier: admin
  OrdererOUIdentifier:
    Certificate: cacerts/localhost-9054-ca-bankc.pem
    OrganizationalUnitIdentifier: orderer' > "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/config.yaml"

  echo "Registering peer0"
  set -x
  fabric-ca-client register --caname ca-bankc --id.name peer0 --id.secret peer0pw --id.type peer --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering user"
  set -x
  fabric-ca-client register --caname ca-bankc --id.name user1 --id.secret user1pw --id.type client --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering the org admin"
  set -x
  fabric-ca-client register --caname ca-bankc --id.name bankcadmin --id.secret bankcadminpw --id.type admin --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Generating the peer0 msp"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:9054 --caname ca-bankc -M "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/msp" --csr.hosts peer0.bankc.example.com --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/msp/config.yaml"

  echo "Generating the peer0-tls certificates"
  set -x
  fabric-ca-client enroll -u https://peer0:peer0pw@localhost:9054 --caname ca-bankc -M "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls" --enrollment.profile tls --csr.hosts peer0.bankc.example.com --csr.hosts localhost --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/ca.crt"
  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/signcerts/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/server.crt"
  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/keystore/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/server.key"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/tlscacerts"
  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/tlscacerts/ca.crt"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankc.example.com/tlsca"
  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/tls/tlscacerts/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/tlsca/tlsca.bankc.example.com-cert.pem"

  mkdir -p "${PWD}/organizations/peerOrganizations/bankc.example.com/ca"
  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/peers/peer0.bankc.example.com/msp/cacerts/"* "${PWD}/organizations/peerOrganizations/bankc.example.com/ca/ca.bankc.example.com-cert.pem"

  echo "Generating the user msp"
  set -x
  fabric-ca-client enroll -u https://user1:user1pw@localhost:9054 --caname ca-bankc -M "${PWD}/organizations/peerOrganizations/bankc.example.com/users/User1@bankc.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankc.example.com/users/User1@bankc.example.com/msp/config.yaml"

  echo "Generating the org admin msp"
  set -x
  fabric-ca-client enroll -u https://bankcadmin:bankcadminpw@localhost:9054 --caname ca-bankc -M "${PWD}/organizations/peerOrganizations/bankc.example.com/users/Admin@bankc.example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/bankc/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/peerOrganizations/bankc.example.com/msp/config.yaml" "${PWD}/organizations/peerOrganizations/bankc.example.com/users/Admin@bankc.example.com/msp/config.yaml"
}

function createOrderer() {
  echo "Enrolling the CA admin for Orderer"
  mkdir -p organizations/ordererOrganizations/example.com

  export FABRIC_CA_CLIENT_HOME=${PWD}/organizations/ordererOrganizations/example.com

  set -x
  fabric-ca-client enroll -u https://admin:adminpw@localhost:11054 --caname ca-orderer --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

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
    OrganizationalUnitIdentifier: orderer' > "${PWD}/organizations/ordererOrganizations/example.com/msp/config.yaml"

  echo "Registering orderer"
  set -x
  fabric-ca-client register --caname ca-orderer --id.name orderer --id.secret ordererpw --id.type orderer --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Registering the orderer admin"
  set -x
  fabric-ca-client register --caname ca-orderer --id.name ordererAdmin --id.secret ordererAdminpw --id.type admin --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

  echo "Generating the orderer msp"
  set -x
  fabric-ca-client enroll -u https://orderer:ordererpw@localhost:11054 --caname ca-orderer -M "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp" --csr.hosts orderer.example.com --csr.hosts localhost --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/ordererOrganizations/example.com/msp/config.yaml" "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/config.yaml"

  echo "Generating the orderer-tls certificates"
  set -x
  fabric-ca-client enroll -u https://orderer:ordererpw@localhost:11054 --caname ca-orderer -M "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls" --enrollment.profile tls --csr.hosts orderer.example.com --csr.hosts localhost --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/ca.crt"
  cp "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/signcerts/"* "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.crt"
  cp "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/keystore/"* "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/server.key"

  mkdir -p "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts"
  cp "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

  mkdir -p "${PWD}/organizations/ordererOrganizations/example.com/msp/tlscacerts"
  cp "${PWD}/organizations/ordererOrganizations/example.com/orderers/orderer.example.com/tls/tlscacerts/"* "${PWD}/organizations/ordererOrganizations/example.com/msp/tlscacerts/tlsca.example.com-cert.pem"

  echo "Generating the admin msp"
  set -x
  fabric-ca-client enroll -u https://ordererAdmin:ordererAdminpw@localhost:11054 --caname ca-orderer -M "${PWD}/organizations/ordererOrganizations/example.com/users/Admin@example.com/msp" --tls.certfiles "${PWD}/organizations/fabric-ca/ordererOrg/tls-cert.pem"
  { set +x; } 2>/dev/null

  cp "${PWD}/organizations/ordererOrganizations/example.com/msp/config.yaml" "${PWD}/organizations/ordererOrganizations/example.com/users/Admin@example.com/msp/config.yaml"
}
