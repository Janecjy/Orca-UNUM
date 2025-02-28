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
# EXP_NAME="c220g1-031121 c220g2-010630 c220g5-110917 c220g2-010809 c220g1-030624 c220g2-010616 c220g2-010632 c220g1-030630 c220g2-011115 c220g1-031122 c220g2-010622 c220g2-011008 c220g2-011118 c220g2-011001 c220g2-010818 c220g5-110923 c220g5-110931 c220g2-010611 c220g1-030608 c220g1-031109 c220g2-011002 c220g1-031110 c220g1-030602 c220g2-010823 c220g2-010825 c220g2-011114 c220g2-010629 c220g2-011121 c220g5-110910 c220g2-011131 c220g2-011128 c220g1-030614 c220g2-010822"
# EXP_NAME="clnode146 clnode157 clnode169 clnode137 clnode165 clnode115 clnode122 clnode160 clnode097 clnode155 clnode136 clnode179 clnode140 clnode152 clnode177 clnode134 clnode178 clnode167 clnode113 clnode173 clnode108 clnode164 clnode175 clnode131 clnode174 clnode144"
# EXP_NAME="apt086 apt107 apt020 apt109 apt112 apt096 apt081 apt019 apt076 apt073 apt003 apt091 apt120 apt015 apt098 apt102 apt004 apt002 apt026 apt001 apt113 apt092 apt018 apt005 apt075 apt097"
EXP_NAME="c220g5-111230 c220g5-110921 c220g5-110526 c220g5-110510 c220g5-120129 c220g5-111207 c220g5-111228 c220g5-110521 c220g5-110415 c220g5-120130 c220g5-110424 c220g5-120127 c220g5-111223 c220g5-110425 c220g5-110406 c220g5-110912 c220g5-110903"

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
