#!/bin/bash
# Orchestration script to distribute and run cluster setup across nodes
# Usage: ./orchestrate-cluster.sh --primary ai-hub-host --nodes dexter:10.10.1.2,towertwo:10.10.2.2 \
#        --user root --script-dir ./scripts [--no-ceph] [--skip-bios]

set -euo pipefail
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
log(){ echo -e "${GREEN}[$(date +%H:%M:%S)] $*${NC}"; }
warn(){ echo -e "${YELLOW}[WARN] $*${NC}"; }
err(){ echo -e "${RED}[ERR] $*${NC}" >&2; }

PRIMARY_HOST=""
NODE_SPECS=""
SSH_USER="root"
SCRIPT_DIR="./scripts"
SKIP_BIOS_FLAG=""
NO_CEPH_FLAG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --primary) PRIMARY_HOST="$2"; shift 2;;
    --nodes) NODE_SPECS="$2"; shift 2;;
    --user) SSH_USER="$2"; shift 2;;
    --script-dir) SCRIPT_DIR="$2"; shift 2;;
    --skip-bios) SKIP_BIOS_FLAG="--skip-bios"; shift;;
    --no-ceph) NO_CEPH_FLAG="--skip-ceph"; shift;;
    -h|--help) grep '^# ' "$0" | sed 's/^# //'; exit 0;;
    *) err "Unknown arg $1"; exit 1;;
  esac
done

[[ -n $PRIMARY_HOST && -n $NODE_SPECS ]] || { err "--primary and --nodes required"; exit 1; }

IFS=',' read -r -a NODE_ARRAY <<< "$NODE_SPECS"

check_tools(){
  for t in ssh scp; do command -v $t >/dev/null || { err "$t required"; exit 1; }; done
}

deploy_primary(){
  log "Deploying to primary host $PRIMARY_HOST"
  scp -q ${SCRIPT_DIR}/ai-hub-cluster-setup.sh ${SSH_USER}@${PRIMARY_HOST}:/root/
  ssh -q ${SSH_USER}@${PRIMARY_HOST} "chmod +x /root/ai-hub-cluster-setup.sh && /root/ai-hub-cluster-setup.sh ${SKIP_BIOS_FLAG} ${NO_CEPH_FLAG} --post-bios" || warn "Primary setup returned non-zero"
}

deploy_nodes(){
  for spec in "${NODE_ARRAY[@]}"; do
    local name="${spec%%:*}" ip="${spec##*:}"
    log "Deploying to node $name ($ip)"
    scp -q ${SCRIPT_DIR}/node-setup.sh ${SSH_USER}@${ip}:/root/
    ssh -q ${SSH_USER}@${ip} "chmod +x /root/node-setup.sh && /root/node-setup.sh --cluster-ip $(getent ahosts ${PRIMARY_HOST} | awk 'NR==1{print $1}') --name ${name} --link1 10.10.1.2/30 --link2 10.10.2.2/30" || warn "Node $name setup issue"
  done
}

main(){
  check_tools
  deploy_primary
  deploy_nodes
  log "Orchestration complete. Validate with cluster-health-check.sh on primary."
}

main "$@"