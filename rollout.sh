#!/usr/bin/env bash
set -euo pipefail

# Single-button rollout script for the Dressing project (SIS #6)
# Usage:
#   ./rollout.sh up       - Provision VMs with Terraform, then configure & test with Ansible
#   ./rollout.sh destroy  - Destroy all Terraform-managed VMs
#   ./rollout.sh rebuild  - Destroy everything and recreate from scratch (full demo)
#   ./rollout.sh test     - Run smoke tests against the provisioned tf-newvm

export PATH="$HOME/.local/bin:$HOME/Library/Python/3.12/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$ROOT_DIR/terraform"
ANSIBLE_DIR="$ROOT_DIR/ansible"
INVENTORY_FILE="$ANSIBLE_DIR/inventory-tf.ini"
SSH_USER="${SSH_USER:-raimbekq75}"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/dressing_automation_bot}"
SSH_PUB_KEY="${SSH_PUB_KEY:-$HOME/.ssh/dressing_automation_bot.pub}"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: '$1' not found in PATH." >&2
    exit 1
  fi
}

wait_for_ssh() {
  local ip="$1"
  echo "==> Waiting for SSH on $SSH_USER@$ip ..."
  for i in $(seq 1 30); do
    if ssh -i "$SSH_KEY" \
         -o BatchMode=yes \
         -o StrictHostKeyChecking=no \
         -o UserKnownHostsFile=/dev/null \
         -o ConnectTimeout=5 \
         "$SSH_USER@$ip" "echo SSH_READY" >/dev/null 2>&1; then
      echo "    SSH is ready (attempt $i)."
      return 0
    fi
    sleep 5
  done
  echo "ERROR: Timed out waiting for SSH on $ip" >&2
  exit 1
}

write_inventory() {
  local ip="$1"
  cat > "$INVENTORY_FILE" <<EOF
[dressing]
tf-newvm ansible_host=$ip ansible_user=$SSH_USER ansible_ssh_private_key_file=$SSH_KEY ansible_ssh_common_args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null'
EOF
  echo "==> Generated $INVENTORY_FILE (host: $ip)"
}

cmd_up() {
  require_cmd terraform
  require_cmd ansible-playbook

  echo "==> [1/4] Provisioning VMs with Terraform..."
  (cd "$TF_DIR" && terraform init -input=false && terraform apply -auto-approve)

  local vm_ip
  vm_ip="$(cd "$TF_DIR" && terraform output -raw tf_newvm_external_ip)"
  echo "==> [2/4] tf-newvm external IP: $vm_ip"

  write_inventory "$vm_ip"
  wait_for_ssh "$vm_ip"

  echo "==> [3/4] Configuring tf-newvm with Ansible (Docker, users, permissions, Dressing stack, smoke tests)..."
  ansible-playbook -i "$INVENTORY_FILE" "$ANSIBLE_DIR/site.yml"

  echo "==> [4/4] Running final verification checks..."
  cmd_test
  echo ""
  echo "ROLLOUT COMPLETE! All VMs provisioned, configured, and verified."
}

cmd_destroy() {
  require_cmd terraform
  echo "==> Destroying all Terraform-managed VMs..."
  (cd "$TF_DIR" && terraform destroy -auto-approve)
  rm -f "$INVENTORY_FILE"
  echo "==> Destroy complete."
}

cmd_test() {
  require_cmd terraform
  local vm_ip
  vm_ip="$(cd "$TF_DIR" && terraform output -raw tf_newvm_external_ip)"
  echo "==> Running smoke tests on tf-newvm ($vm_ip)..."

  ssh -i "$SSH_KEY" \
      -o BatchMode=yes \
      -o StrictHostKeyChecking=no \
      -o UserKnownHostsFile=/dev/null \
      "$SSH_USER@$vm_ip" bash -s <<'REMOTE'
set -euo pipefail
echo "  [1] systemd dressing.service: $(systemctl is-active dressing) / $(systemctl is-enabled dressing)"
echo "  [2] Running Docker containers:"
sudo docker ps --format "      {{.Names}} | {{.Image}} | {{.Status}}"
echo "  [3] API check (http://127.0.0.1:8080/api/items):"
curl -fsS http://127.0.0.1:8080/api/items
echo ""
echo "  [4] Security isolation check:"
sudo -u frontend test -r /opt/dressing-project/api && exit 1 || echo "      PASS: frontend cannot read /opt/dressing-project/api"
sudo -u backend  test -r /opt/dressing-project/frontend && exit 1 || echo "      PASS: backend cannot read /opt/dressing-project/frontend"
REMOTE
}

case "${1:-up}" in
  up)      cmd_up ;;
  destroy) cmd_destroy ;;
  rebuild) cmd_destroy && cmd_up ;;
  test)    cmd_test ;;
  *)
    echo "Usage: $0 {up|destroy|rebuild|test}" >&2
    exit 1
    ;;
esac
