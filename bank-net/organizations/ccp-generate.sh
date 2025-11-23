#!/bin/bash

function one_line_pem {
    echo "`awk 'NF {sub(/\\n/, ""); printf "%s\\\\\\\n",$0;}' $1`"
}

function json_ccp {
    local PP=$(one_line_pem $4)
    local CP=$(one_line_pem $5)
    sed -e "s/\${ORG}/$1/" \
        -e "s/\${P0PORT}/$2/" \
        -e "s/\${CAPORT}/$3/" \
        -e "s#\${PEERPEM}#$PP#" \
        -e "s#\${CAPEM}#$CP#" \
        organizations/ccp-template.json
}

function yaml_ccp {
    local PP=$(one_line_pem $4)
    local CP=$(one_line_pem $5)
    sed -e "s/\${ORG}/$1/" \
        -e "s/\${P0PORT}/$2/" \
        -e "s/\${CAPORT}/$3/" \
        -e "s#\${PEERPEM}#$PP#" \
        -e "s#\${CAPEM}#$CP#" \
        organizations/ccp-template.yaml | sed -e $'s/\\\\n/\\\n        /g'
}

ORG=banka
P0PORT=7051
CAPORT=7054
PEERPEM=organizations/peerOrganizations/banka.example.com/tlsca/tlsca.banka.example.com-cert.pem
CAPEM=organizations/peerOrganizations/banka.example.com/ca/ca.banka.example.com-cert.pem

echo "$(json_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/banka.example.com/connection-banka.json
echo "$(yaml_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/banka.example.com/connection-banka.yaml

ORG=bankb
P0PORT=9051
CAPORT=8054
PEERPEM=organizations/peerOrganizations/bankb.example.com/tlsca/tlsca.bankb.example.com-cert.pem
CAPEM=organizations/peerOrganizations/bankb.example.com/ca/ca.bankb.example.com-cert.pem

echo "$(json_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/bankb.example.com/connection-bankb.json
echo "$(yaml_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/bankb.example.com/connection-bankb.yaml

ORG=bankc
P0PORT=11051
CAPORT=9054
PEERPEM=organizations/peerOrganizations/bankc.example.com/tlsca/tlsca.bankc.example.com-cert.pem
CAPEM=organizations/peerOrganizations/bankc.example.com/ca/ca.bankc.example.com-cert.pem

echo "$(json_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/bankc.example.com/connection-bankc.json
echo "$(yaml_ccp $ORG $P0PORT $CAPORT $PEERPEM $CAPEM)" > organizations/peerOrganizations/bankc.example.com/connection-bankc.yaml
