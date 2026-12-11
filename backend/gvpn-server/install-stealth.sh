#!/usr/bin/env bash
# Adds Stealth to a G Server that already runs install.sh: AmneziaWG on
# UDP 443 and VLESS + Reality (Xray) on TCP 443. Both are free, open-source
# software; nothing to sign up for.
#
#   sudo bash install-stealth.sh                       # Reality looks like www.microsoft.com
#   sudo GVPN_REALITY_SNI=dl.google.com bash install-stealth.sh
#
# ALSO open TCP 443 and UDP 443 in the Oracle Cloud console (the subnet's
# security list, ingress from 0.0.0.0/0), as for 51820 before.
#
# Safe to re-run: keys, obfuscation values and users are kept.
set -euo pipefail
# Name the command and line if anything stops the script.
trap 'echo "ERROR: line $LINENO: $BASH_COMMAND (exit $?)" >&2' ERR

[[ $EUID -eq 0 ]] || { echo "Run with sudo."; exit 1; }
[[ -f /etc/gvpn-agent.env ]] || { echo "Run install.sh first."; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
ENVF=/etc/gvpn-agent.env

AWG_PORT=443
AWG_NETWORK=10.67.0.0/16
AWG_ADDR=10.67.0.1/16
REALITY_PORT=443
XRAY_API=127.0.0.1:10085
SNI="${GVPN_REALITY_SNI:-$(grep -s '^GVPN_REALITY_SNI=' $ENVF | cut -d= -f2- || true)}"
SNI="${SNI:-www.microsoft.com}"

# Sets KEY=VALUE in the agent's env file, replacing any earlier value.
setenv() { sed -i "/^$1=/d" $ENVF; echo "$1=$2" >> $ENVF; }
# Prints the value, or nothing when unset. Always succeeds, so `set -e`
# does not stop the script on a key that is not there yet.
getenv() { grep -s "^$1=" $ENVF | cut -d= -f2- || true; }

WAN_IF=$(ip -4 route show default | awk '{print $5; exit}')
export DEBIAN_FRONTEND=noninteractive

echo "== AmneziaWG"
if ! command -v awg >/dev/null; then
  apt-get install -y -q software-properties-common "linux-headers-$(uname -r)" || apt-get install -y -q software-properties-common
  add-apt-repository -y ppa:amnezia/ppa
  apt-get update -q
  apt-get install -y -q amneziawg amneziawg-tools
fi

# Obfuscation values: random once, then kept. Junk packets before the
# handshake (Jc, Jmin, Jmax), padded handshake sizes (S1, S2) and changed
# message headers (H1 to H4). Phones receive them from the agent.
if [[ -z "$(getenv GVPN_AWG_JC)" ]]; then
  rnd() { shuf -i "$1-$2" -n 1; }
  S1=$(rnd 15 150); S2=$(rnd 15 150)
  while [[ $((S1 + 56)) -eq $S2 ]]; do S2=$(rnd 15 150); done
  setenv GVPN_AWG_JC "$(rnd 4 12)"
  setenv GVPN_AWG_JMIN 8
  setenv GVPN_AWG_JMAX "$(rnd 60 120)"
  setenv GVPN_AWG_S1 "$S1"
  setenv GVPN_AWG_S2 "$S2"
  # Four distinct headers, never 1 to 4 (plain WireGuard's).
  H=$(python3 -c "import random; s=set()
while len(s)<4: s.add(random.randint(5, 2**31-1))
print(' '.join(map(str, s)))")
  read -r H1 H2 H3 H4 <<<"$H"
  setenv GVPN_AWG_H1 "$H1"; setenv GVPN_AWG_H2 "$H2"; setenv GVPN_AWG_H3 "$H3"; setenv GVPN_AWG_H4 "$H4"
fi
setenv GVPN_AWG_PORT $AWG_PORT
setenv GVPN_AWG_NETWORK $AWG_NETWORK

install -d -m 700 /etc/amnezia/amneziawg
cat > /etc/amnezia/amneziawg/awg0.conf <<CONF
[Interface]
Address = $AWG_ADDR
ListenPort = $AWG_PORT
PrivateKey = $(cat /etc/wireguard/server.key)
Jc = $(getenv GVPN_AWG_JC)
Jmin = $(getenv GVPN_AWG_JMIN)
Jmax = $(getenv GVPN_AWG_JMAX)
S1 = $(getenv GVPN_AWG_S1)
S2 = $(getenv GVPN_AWG_S2)
H1 = $(getenv GVPN_AWG_H1)
H2 = $(getenv GVPN_AWG_H2)
H3 = $(getenv GVPN_AWG_H3)
H4 = $(getenv GVPN_AWG_H4)
PostUp = iptables -t nat -A POSTROUTING -s $AWG_NETWORK -o $WAN_IF -j MASQUERADE
PostDown = iptables -t nat -D POSTROUTING -s $AWG_NETWORK -o $WAN_IF -j MASQUERADE
CONF
chmod 600 /etc/amnezia/amneziawg/awg0.conf
systemctl enable -q awg-quick@awg0
systemctl restart awg-quick@awg0

echo "== Xray (VLESS + Reality)"
if [[ ! -x /usr/local/bin/xray ]]; then
  bash -c "$(curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
fi
if [[ -z "$(getenv GVPN_REALITY_PRIVATE_KEY)" ]]; then
  # Newer Xray prints "PrivateKey:" and "Password:" (the public key); older
  # prints "Private key:" and "Public key:". Both are read.
  KEYS=$(/usr/local/bin/xray x25519)
  PRIV=$(echo "$KEYS" | grep -i '^private' | awk -F': *' '{print $2}')
  PUB=$(echo "$KEYS" | grep -iE '^(public key|password)' | awk -F': *' '{print $2}')
  [[ -n "$PRIV" && -n "$PUB" ]] || { echo "Could not read xray x25519 output:"; echo "$KEYS"; exit 1; }
  setenv GVPN_REALITY_PRIVATE_KEY "$PRIV"
  setenv GVPN_REALITY_PUBLIC_KEY "$PUB"
  setenv GVPN_REALITY_SHORT_ID "$(head -c 8 /dev/urandom | od -An -tx1 | tr -d ' \n')"
fi
setenv GVPN_REALITY_PORT $REALITY_PORT
setenv GVPN_REALITY_SNI "$SNI"
setenv GVPN_XRAY_API $XRAY_API

install -d -m 755 /var/lib/gvpn-agent/xray
# The agent's private directory must let Xray (user nobody) reach its file.
chmod 711 /var/lib/gvpn-agent
USERS=/var/lib/gvpn-agent/xray/reality.json

# Base config: the local API the agent adds phones through, and direct out.
# The Reality inbound itself is in $USERS, which the agent rewrites with
# every phone; this run writes it once with the phones already registered.
cat > /usr/local/etc/xray/config.json <<JSON
{
  "log": {"loglevel": "warning", "access": "none"},
  "api": {"tag": "api", "listen": "$XRAY_API", "services": ["HandlerService"]},
  "outbounds": [{"protocol": "freedom", "tag": "direct"}, {"protocol": "blackhole", "tag": "block"}]
}
JSON
# The agent module reads its settings from the environment, so load the
# env file into Python's (sourcing it in bash would break on names with spaces).
python3 - "$HERE/agent.py" <<'PY'
import importlib.util, os, sys
for line in open("/etc/gvpn-agent.env"):
    if "=" in line and not line.startswith("#"):
        key, value = line.rstrip("\n").split("=", 1)
        os.environ[key] = value
spec = importlib.util.spec_from_file_location("agent", sys.argv[1])
agent = importlib.util.module_from_spec(spec)
spec.loader.exec_module(agent)
agent.write_reality_users(agent.load_peers())
PY

install -d /etc/systemd/system/xray.service.d
cat > /etc/systemd/system/xray.service.d/gvpn.conf <<UNIT
[Service]
ExecStart=
ExecStart=/usr/local/bin/xray run -c /usr/local/etc/xray/config.json -c $USERS
UNIT

echo "== Firewall"
allow() { iptables -C "$@" 2>/dev/null || iptables -I "$@"; }
allow INPUT 1 -p udp --dport $AWG_PORT -j ACCEPT
allow INPUT 1 -p tcp --dport $REALITY_PORT -j ACCEPT
allow FORWARD 1 -i awg0 -j ACCEPT
allow FORWARD 1 -o awg0 -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
netfilter-persistent save >/dev/null

echo "== Agent"
install -m 755 "$HERE/agent.py" /opt/gvpn-agent/agent.py
# The agent now also runs awg and xray api; both live outside its old paths.
install -d /etc/systemd/system/gvpn-agent.service.d
cat > /etc/systemd/system/gvpn-agent.service.d/stealth.conf <<UNIT
[Unit]
After=awg-quick@awg0.service xray.service
[Service]
ReadWritePaths=/var/lib/gvpn-agent /var/lib/gvpn-agent/xray
UNIT
systemctl daemon-reload
systemctl enable -q xray
systemctl restart xray
systemctl restart gvpn-agent
sleep 2

echo
echo "== Done"
systemctl is-active --quiet awg-quick@awg0 && echo "   AmneziaWG: running on UDP $AWG_PORT" || echo "   AmneziaWG: NOT running (journalctl -u awg-quick@awg0)"
systemctl is-active --quiet xray && echo "   Reality:   running on TCP $REALITY_PORT, looks like $SNI" || echo "   Reality:   NOT running (journalctl -u xray)"
systemctl is-active --quiet gvpn-agent && echo "   Agent:     running" || echo "   Agent:     NOT running (journalctl -u gvpn-agent)"
echo
echo "   Open TCP 443 and UDP 443 in the Oracle Cloud console if you have not."
echo "   Phones get Stealth the next time they connect to this G Server."
