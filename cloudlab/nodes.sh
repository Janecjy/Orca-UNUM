#!/usr/bin/env bash
# Arguments:
# 1: Name of the experiment
# 2: Start node of experiment
# 3: End node of experiment
# 4: CLOUDLAB_CLUSTER   
# 5: CLOUDLAB_USERNAME
# 6: -a/--all to denote that all nodes have to be used

# EXP_NAME=$1
NUM_NODE=$3
NODE_PREFIX="node"

DOMAIN=$4
USER_NAME=$5

if [ -z "${DOMAIN}" ] || [ -z "${USER_NAME}" ]; then
  echo "Error: DOMAIN ($DOMAIN) or USER_NAME ($USER_NAME) is not set or is empty"
  exit 1
fi

# if [[ "$DOMAIN" == "wisc.cloudlab.us" || "$DOMAIN" == "utah.cloudlab.us" ]]; then
#   PROJECT_EXT="verifiedmlsys-PG0"
# elif [[ "$DOMAIN" == "emulab.net" ]]; then
#   PROJECT_EXT="verifiedmlsys"
# else
#   echo "Invalid DOMAIN: $DOMAIN"
#   exit 1
# fi

# EXP_NAME="c220g2-011131"
# EXP_NAME="c220g5-111230 c220g5-110921 c220g5-110526 c220g5-110510 c220g5-120129 c220g5-111207 c220g5-111228 c220g5-110521 c220g5-110415 c220g5-120130 c220g5-110424 c220g5-120127 c220g5-111223 c220g5-110425 c220g5-110406 c220g5-110912 c220g5-110903"
EXP_NAME="clnode009 clnode169 clnode136 clnode152 clnode178 clnode004 clnode144 clnode167 clnode037 clnode177 clnode160 clnode180 clnode140 clnode179 clnode175 clnode174 clnode173 clnode134 clnode164 clnode157 clnode146"

# Some nodes' NICs might constantly fail, set SKIP_NODES to skip those nodes
# SKIP_NODES="7"
SKIP_NODES=""

# Manually override the order in which the nodes are listed
# SKIP_NODES and -a (--all) will not work
MANUAL_ORDER=""

if [ -z "$MANUAL_ORDER" ]; then
  for exp in $EXP_NAME; do
    skip=0
    if [ "$6" != "-a" ] && [ "$6" != "--all" ]; then
      for node in $SKIP_NODES; do
        if [ "$exp" == "$node" ]; then
          skip=1
          break
        fi
      done
    fi
    if [ $skip -eq 0 ]; then
      echo "$USER_NAME@$exp.$DOMAIN"
    fi
  done
else
  for exp in $EXP_NAME; do
    echo "$USER_NAME@$exp.$DOMAIN"
  done
fi
