#!/usr/bin/env bash
# Turns on Stealth (AmneziaWG + VLESS Reality) on the G Server, from your Mac.
#
#   bash backend/gvpn-server/enable-stealth.sh
#
# 1. Opens TCP 443 and UDP 443 in the server subnet's security list (OCI CLI).
# 2. Copies agent.py and install-stealth.sh to the server and runs the install.
# 3. Checks that the agent reports both Stealth ways.
#
# Needs the OCI CLI set up (as for oci-launch.sh) and the SSH key the server
# was created with. Safe to re-run: rules already present are not added twice,
# and install-stealth.sh keeps existing keys.
set -euo pipefail

NAME="${GVPN_INSTANCE:-gserver-fra-1}"
SSH_USER="${GVPN_SSH_USER:-ubuntu}"
HERE="$(cd "$(dirname "$0")" && pwd)"

die() { echo "ERROR: $*" >&2; exit 1; }
command -v oci >/dev/null || die "OCI CLI not found. Run: brew install oci-cli && oci setup bootstrap"

C=$(awk -F= '/^tenancy[[:space:]]*=/{gsub(/[[:space:]]/,"",$2); print $2; exit}' ~/.oci/config)
[[ -n "$C" ]] || die "No tenancy in ~/.oci/config"

echo "== Finding $NAME"
INSTANCE=$(oci compute instance list -c "$C" --display-name "$NAME" --lifecycle-state RUNNING \
  --query 'data[0].id' --raw-output)
[[ "$INSTANCE" == ocid1.instance* ]] || die "$NAME is not running"
VNIC=$(oci compute instance list-vnics --instance-id "$INSTANCE" --query 'data[0]' 2>/dev/null)
IP=$(printf '%s' "$VNIC" | python3 -c 'import json,sys; print(json.load(sys.stdin)["public-ip"])')
SUBNET=$(printf '%s' "$VNIC" | python3 -c 'import json,sys; print(json.load(sys.stdin)["subnet-id"])')
echo "   public IP: $IP"

echo "== Opening TCP 443 and UDP 443"
for SL in $(oci network subnet get --subnet-id "$SUBNET" --query 'data."security-list-ids"' --raw-output \
  | python3 -c 'import json,sys; print(" ".join(json.load(sys.stdin)))'); do
  RULES=$(oci network security-list get --security-list-id "$SL" --query 'data."ingress-security-rules"')
  NEW=$(printf '%s' "$RULES" | python3 -c '
import json, sys
rules = json.load(sys.stdin)

def has(proto, key):
    """True when a rule from anywhere already allows port 443 on this protocol."""
    for r in rules:
        if r.get("protocol") != proto or r.get("source") != "0.0.0.0/0":
            continue
        rng = ((r.get(key) or {}).get("destination-port-range")) or {}
        if rng.get("min", 0) <= 443 <= rng.get("max", -1):
            return True
    return False

added = 0
for proto, key, label in (("6", "tcp-options", "Reality"), ("17", "udp-options", "AmneziaWG")):
    if not has(proto, key):
        rules.append({
            "protocol": proto, "source": "0.0.0.0/0", "source-type": "CIDR_BLOCK",
            "is-stateless": False, "description": f"G VPN Stealth ({label})",
            key: {"destination-port-range": {"min": 443, "max": 443}},
        })
        added += 1
print(json.dumps(rules) if added else "")
')
  if [[ -n "$NEW" ]]; then
    oci network security-list update --security-list-id "$SL" --ingress-security-rules "$NEW" --force >/dev/null
    echo "   added to $SL"
  else
    echo "   already open in $SL"
  fi
done

echo "== Installing Stealth on $IP"
scp -q "$HERE/agent.py" "$HERE/install-stealth.sh" "$SSH_USER@$IP:/tmp/"
ssh -t "$SSH_USER@$IP" 'mkdir -p ~/gvpn-stealth && mv /tmp/agent.py /tmp/install-stealth.sh ~/gvpn-stealth/ && sudo bash ~/gvpn-stealth/install-stealth.sh'

echo "== Checking"
ssh "$SSH_USER@$IP" '
  for s in awg-quick@awg0 xray gvpn-agent; do printf "   %-16s %s\n" "$s" "$(systemctl is-active "$s")"; done
  printf "   %-16s %s\n" "TCP 443 (Reality)" "$(sudo ss -Htln sport = :443 | grep -q . && echo listening || echo NOT listening)"
  printf "   %-16s %s\n" "UDP (AWG) port" "$(sudo awg show awg0 listen-port 2>/dev/null || echo none)"
'
echo "Done. All three services should be active, TCP 443 listening and the AWG port 443."
