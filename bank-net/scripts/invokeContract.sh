#!/bin/bash

# O'Reilly - Accelerated Hands-on Smart Contract Development with Hyperledger Fabric V2
# farma ledger supply chain network
# Author: Brian Wu
# invoke smart contract
CHANNEL_NAME=bankchannel
CC_SRC_LANGUAGE=javascript
VERSION=1
DELAY=3
MAX_RETRY=5
VERBOSE=true
CHINCODE_NAME="bankContract"
FABRIC_CFG_PATH=$PWD/../config/

# import utils
. scripts/utils.sh

chaincodeInvokeInit() {
  parsePeerConnectionParameters $@
  res=$?
  verifyResult $res "Invoke transaction failed on channel '$CHANNEL_NAME' due to uneven number of peer and org parameters "
  starCallFuncWithStepLog "chaincodeInvokeInit" 1
  set -x
  peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED --cafile "$ORDERER_CA" -C $CHANNEL_NAME -n ${CHINCODE_NAME} "${PEER_CONN_PARMS[@]}"  -c '{"function":"instantiate","Args":[]}' >&log.txt
  res=$?
  set +x
  cat log.txt
  verifyResult $res "Invoke execution on $PEERS failed "
  endCallFuncLogWithMsg "chaincodeInvokeInit" "Invoke transaction successful"
  echo
}

invokeIssueToken() {
  parsePeerConnectionParameters $@
  echo "invokeIssueToken--> accountId:$accountId, amount:$amount"
  res=$?
  verifyResult $res "Invoke transaction failed on channel '$CHANNEL_NAME' due to uneven number of peer and org parameters "
  starCallFuncWithStepLog "invokeIssueToken" 2
  set -x
  peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED --cafile "$ORDERER_CA" -C $CHANNEL_NAME -n ${CHINCODE_NAME} "${PEER_CONN_PARMS[@]}"  -c "{\"function\":\"issueToken\",\"Args\":[\"$accountId\",\"$amount\"]}" >&log.txt
  res=$?
  set +x
  cat log.txt
  verifyResult $res "Invoke execution on $PEERS failed "
  endCallFuncLogWithMsg "invokeIssueToken" "Invoke transaction successful"
  echo
}

invokeTransferToken() {
  parsePeerConnectionParameters $@
  echo "invokeTransferToken--> fromAccountId:$fromAccountId, toAccountId:$toAccountId, amount:$amount"
  res=$?
  verifyResult $res "Invoke transaction failed on channel '$CHANNEL_NAME' due to uneven number of peer and org parameters "
  starCallFuncWithStepLog "invokeTransferToken" 3
  set -x
  peer chaincode invoke -o localhost:7050 --ordererTLSHostnameOverride orderer.example.com --tls $CORE_PEER_TLS_ENABLED --cafile "$ORDERER_CA" -C $CHANNEL_NAME -n ${CHINCODE_NAME} "${PEER_CONN_PARMS[@]}"  -c "{\"function\":\"transferToken\",\"Args\":[\"$fromAccountId\",\"$toAccountId\",\"$amount\"]}" >&log.txt
  res=$?
  set +x
  cat log.txt
  verifyResult $res "Invoke execution on $PEERS failed "
  endCallFuncLogWithMsg "invokeTransferToken" "Invoke transaction successful"
  echo
}

chaincodeQuery() {
  ORG=$1
  ACCOUNT_ID=$2
  setGlobalVars $ORG
  callStartLog "chaincodeQuery $ACCOUNT_ID"
	local rc=1
	local COUNTER=1
	while [ $rc -ne 0 -a $COUNTER -lt $MAX_RETRY ] ; do
    echo "Attempting to Query peer0.org${ORG} (attempt $COUNTER)..."
    set -x
    peer chaincode query -C $CHANNEL_NAME -n ${CHINCODE_NAME} -c "{\"function\":\"queryBalance\",\"Args\":[\"$ACCOUNT_ID\"]}" >&log.txt
    res=$?
    set +x
		let rc=$res
		COUNTER=$(expr $COUNTER + 1)
		# Only sleep if query failed and we're going to retry
		if [ $rc -ne 0 -a $COUNTER -lt $MAX_RETRY ] ; then
			echo "Query failed, retrying after $DELAY seconds..."
			sleep $DELAY
		fi
	done
  echo
  cat log.txt
  verifyResult $res " Query result on peer0.org${ORG} is INVALID"
  endCallFuncLogWithMsg "chaincodeQuery" "Query successful"
}

chaincodeQueryHistory() {
  ORG=$1
  ACCOUNT_ID=$2
  setGlobalVars $ORG
  callStartLog "chaincodeQueryHistory $ACCOUNT_ID"
	local rc=1
	local COUNTER=1
	while [ $rc -ne 0 -a $COUNTER -lt $MAX_RETRY ] ; do
    echo "Attempting to Query History peer0.org${ORG} (attempt $COUNTER)..."
    set -x
    peer chaincode query -C $CHANNEL_NAME -n ${CHINCODE_NAME} -c "{\"function\":\"queryHistory\",\"Args\":[\"$ACCOUNT_ID\"]}" >&log.txt
    res=$?
    set +x
		let rc=$res
		COUNTER=$(expr $COUNTER + 1)
		# Only sleep if query failed and we're going to retry
		if [ $rc -ne 0 -a $COUNTER -lt $MAX_RETRY ] ; then
			echo "Query failed, retrying after $DELAY seconds..."
			sleep $DELAY
		fi
	done
  echo
  cat log.txt
  verifyResult $res " Query History result on peer0.org${ORG} is INVALID"
  endCallFuncLogWithMsg "chaincodeQueryHistory" "Query History successful"
}

function printHelp() {
  echo "Usage: "
  echo "  invokeContract.sh <Mode>"
  echo "    <Mode>"
  echo "      - 'init' - invoke chaincodeInvokeInit"
  echo "      - 'issue' - invoke issueToken"
  echo "      - 'transfer' - invoke transferToken"
  echo "      - 'query' - query balance"
  echo "      - 'queryHistory' - query account history"
  echo
  echo " Examples:"
  echo "  invokeContract.sh init"
  echo "  invokeContract.sh issue <accountId> <amount>"
  echo "  invokeContract.sh transfer <fromAccountId> <toAccountId> <amount>"
  echo "  invokeContract.sh query <accountId>"
  echo "  invokeContract.sh queryHistory <accountId>"
}

## Parse mode
if [[ $# -lt 1 ]] ; then
  printHelp
  exit 0
else
  MODE=$1
  shift
fi


if [ "${MODE}" == "init" ]; then
  chaincodeInvokeInit 1 2 3
elif [ "${MODE}" == "issue" ]; then
  if [[ $# -ne 2 ]] ; then
    printHelp
    exit 0
  fi
  accountId=$1
  amount=$2
  invokeIssueToken 1 2 3
elif [ "${MODE}" == "transfer" ]; then
  if [[ $# -ne 3 ]] ; then
    printHelp
    exit 0
  fi
  fromAccountId=$1
  toAccountId=$2
  amount=$3
  invokeTransferToken 1 2 3
elif [ "${MODE}" == "query" ]; then
  if [[ $# -ne 1 ]] ; then
    printHelp
    exit 0
  fi
  chaincodeQuery 1 $1
elif [ "${MODE}" == "queryHistory" ]; then
  if [[ $# -ne 1 ]] ; then
    printHelp
    exit 0
  fi
  chaincodeQueryHistory 1 $1
else
  printHelp
  exit 1
fi

exit 0
