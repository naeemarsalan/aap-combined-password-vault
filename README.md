# AAP Combined Password Credential with HashiCorp Vault - Examples

Working examples for the walkthrough *Ansible Automation Platform - Combined Password Credential with HashiCorp Vault*.
The SSH password is split in two: Password1 is stored in AAP, Password2 is stored in HashiCorp Vault (KV v2), and Ansible joins them at job runtime.

| Path | What it is |
|---|---|
| `aap/credential-type-inputs.yml` | Custom credential type - Input Configuration |
| `aap/credential-type-injectors.yml` | Custom credential type - Injector Configuration |
| `inventory/option-a-certified-vars.yml` | Inventory variables, Option A (certified `hashicorp.vault`) |
| `inventory/option-b-community-vars.yml` | Inventory variables, Option B (`community.hashi_vault`) |
| `playbooks/ping.yml` | Connectivity test that relies on the inventory variables |
| `playbooks/test-combined-password.yml` | Step 5 test playbook, Option A in play vars |
| `playbooks/test-combined-password-community.yml` | Step 5 test playbook, Option B in play vars |
| `playbooks/legacy-hashi-vault-broken.yml` | Negative test: why the legacy `hashi_vault 'secret=... field=...'` lookup fails |
| `execution-environment/option-a-aap24/` | ansible-builder definition for Option A on AAP 2.4 (Automation Hub) |
| `execution-environment/option-b/` | ansible-builder definition for Option B |
| `lab/local/run-lab.sh` | Local lab: Vault dev server + SSH target in podman, runs both options and the negative tests |
| `lab/openshift/ssh-target.yaml` | Password-auth SSH target used for the live AAP test |

All passwords in this repo are lab values. Never commit a real `ansible.cfg` with an Automation Hub token.
