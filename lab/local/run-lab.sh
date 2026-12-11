#!/usr/bin/env bash
# Local lab: Vault dev server + password-auth SSH target, then run Option A, Option B
# and the negative tests. Needs podman, python3 and sshpass. Lab values only.
set -euo pipefail
cd "$(dirname "$0")"
python3 -m venv .venv && ./.venv/bin/pip -q install ansible-core hvac
./.venv/bin/ansible-galaxy collection install -p ./collections community.hashi_vault
./.venv/bin/ansible-galaxy collection install -p ./collections git+https://github.com/ansible-collections/hashicorp.vault.git

podman run -d --name lab-vault -p 127.0.0.1:18200:8200 -e VAULT_DEV_ROOT_TOKEN_ID=root-lab \
  -e VAULT_DEV_LISTEN_ADDRESS=0.0.0.0:8200 --cap-add IPC_LOCK docker.io/hashicorp/vault:latest
podman run -d --name lab-ssh -p 127.0.0.1:12222:2222 -e USER_NAME=svc_ansible \
  -e 'USER_PASSWORD=MyPassword123!Secure456' -e PASSWORD_ACCESS=true \
  lscr.io/linuxserver/openssh-server:latest
sleep 10
podman exec lab-ssh apk add -q python3
podman exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN=root-lab lab-vault \
  vault kv put secret/linux/ssh 'ssh_password=!Secure456'

export ANSIBLE_COLLECTIONS_PATH=$PWD/collections ANSIBLE_HOST_KEY_CHECKING=False
export ANSIBLE_SSH_ARGS="-o ControlMaster=no -o ControlPath=none"   # no connection reuse between tests
export COMBINED_USERNAME=svc_ansible PASSWORD1=MyPassword123 VAULT_ADDR=http://127.0.0.1:18200 \
  VAULT_TOKEN=root-lab VAULT_ENGINE_MOUNT_POINT=secret VAULT_SECRET_PATH=linux/ssh VAULT_SECRET_KEY=ssh_password

echo "== Option A (certified)";  ./.venv/bin/ansible-playbook -i inv_certified.yml ../../playbooks/ping.yml
echo "== Option B (community)";  ./.venv/bin/ansible-playbook -i inv_community.yml ../../playbooks/ping.yml
echo "== Negative: wrong Password1 (expect UNREACHABLE)"
PASSWORD1=wrong ./.venv/bin/ansible-playbook -i inv_certified.yml ../../playbooks/ping.yml || true
echo "== Negative: legacy hashi_vault with field= (expect dict)"
./.venv/bin/ansible-playbook -i localhost, ../../playbooks/legacy-hashi-vault-broken.yml
echo "Clean up with: podman rm -f lab-vault lab-ssh"
