#!/bin/bash
# Cluster Health Check Script
# Usage: ./cluster-health-check.sh [--performance]
set -euo pipefail
GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
log(){ echo -e "${GREEN}[$(date +%H:%M:%S)] $*${NC}"; }
warn(){ echo -e "${YELLOW}[WARN] $*${NC}"; }
err(){ echo -e "${RED}[ERROR] $*${NC}" >&2; }
info(){ echo -e "${BLUE}[INFO] $*${NC}"; }

RUN_PERF=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --performance) RUN_PERF=1; shift;;
    -h|--help) grep '^# ' "$0" | sed 's/^# //'; exit 0;;
    *) err "Unknown arg $1"; exit 1;;
  esac
done

title(){ echo; info "==== $* ===="; }

check_system(){
  title System
  uname -a || true
  uptime || true
  free -h || true
  df -h / || true
}

check_network(){
  title Network
  ip -brief addr || true
  ip link show | grep -E 'mtu|state' || true
  for h in ai-hub; do
    ping -c1 -W1 "$h" >/dev/null 2>&1 && log "Ping $h OK" || warn "Ping $h failed"
  done
}

check_mellanox(){
  title Mellanox
  if lspci | grep -i mellanox >/dev/null; then
    log "Mellanox NIC present"
    ethtool -i $(lspci | awk '/Mellanox/ {print $1; exit}' | sed 's/[:.]/_/g') 2>/dev/null || true
  else
    warn "Mellanox NIC not detected"
  fi
}

check_cluster(){
  title Proxmox Cluster
  if command -v pvecm >/dev/null; then
    pvecm status || warn "pvecm status failed"
  else
    warn "pvecm not installed"
  fi
}

check_ceph(){
  title Ceph
  if command -v ceph >/dev/null; then
    ceph -s || warn "ceph -s failed"
    ceph osd tree || true
    ceph df || true
  else
    warn "Ceph not installed"
  fi
}

check_vms(){
  title VMs
  if command -v qm >/dev/null; then
    qm list || warn "qm list failed"
  fi
}

check_ray(){
  title Ray
  if pgrep -f 'ray start' >/dev/null; then
    log "Ray process running"
  else
    warn "Ray not running locally"
  fi
  ss -tnlp | grep -E '6379|8265' || true
}

run_performance_tests(){
  title Performance
  if command -v iperf3 >/dev/null; then
    iperf3 -c ai-hub -P 4 -t 5 || warn "iperf3 test failed"
  else
    warn "iperf3 not installed"
  fi
}

generate_report(){
  title Report
  log "Basic health checks completed"; [[ $RUN_PERF -eq 1 ]] && log "Performance mode included" || log "Performance mode skipped";
}

main(){
  check_system
  check_network
  check_mellanox
  check_cluster
  check_ceph
  check_vms
  check_ray
  [[ $RUN_PERF -eq 1 ]] && run_performance_tests || true
  generate_report
}

main "$@"