#!/bin/bash
# install.sh — Deploy mailrelay to k3s
set -euo pipefail
# mailrelay k3s deployment is already applied via 08-infra-k3s
# This script ensures it's running
kubectl get deployment mailrelay >/dev/null 2>&1 && {
  echo "mailrelay already deployed"
  kubectl rollout status deployment/mailrelay --timeout=120s
} || {
  echo "ERROR: mailrelay k3s manifests not found. Run 08-infra-k3s/install.sh first."
  exit 1
}
