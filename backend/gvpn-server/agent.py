#!/usr/bin/env python3
"""G Server agent: the ONLY thing on a G Server that changes WireGuard peers.

It can add a peer, remove a peer and report health. Nothing else: no shell,
no file access, no traffic inspection. The Firebase backend is its only
intended caller and proves itself with an HMAC signature over every request.

PRIVACY, BY CONSTRUCTION
  * Requests carry PUBLIC keys only. A phone's private key is generated on
    the phone and never travels.
  * No client IP addresses are logged: log_message is silenced below, and
    WireGuard itself keeps no logs (only the last handshake time, in memory).
  * The peer store maps public key -> tunnel address. Nothing about who the
    user is, where they connect from, or what they do.

STEALTH (optional, set up by install-stealth.sh)
  * AmneziaWG on awg0: the same keys and peers as wg0, with junk packets and
    changed headers so censors' traffic filters do not recognise WireGuard.
    Each peer gets the address with the same host part in GVPN_AWG_NETWORK.
  * VLESS + Reality in Xray: the connection looks like ordinary HTTPS to a
    well-known site. Each phone gets a UUID derived from its public key, so
    nothing new is stored about it. Users are added to the running Xray over
    its local API and kept in a file Xray reads at start.

Standard library only, so the server needs nothing beyond python3 and
wireguard-tools (plus amneziawg-tools and xray when stealth is on).
"""

import base64
import binascii
import hashlib
import hmac
import ipaddress
import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

SECRET = os.environ["GVPN_AGENT_SECRET"].encode()
ENDPOINT = os.environ["GVPN_ENDPOINT"]  # public IP or hostname, without port
PORT = int(os.environ.get("GVPN_WG_PORT", "51820"))
LISTEN = int(os.environ.get("GVPN_AGENT_PORT", "8443"))
IFACE = os.environ.get("GVPN_WG_IFACE", "wg0")
NETWORK = ipaddress.ip_network(os.environ.get("GVPN_NETWORK", "10.66.0.0/16"))
DNS = os.environ.get("GVPN_DNS", "9.9.9.9, 149.112.112.112")
STORE = os.environ.get("GVPN_STORE", "/var/lib/gvpn-agent/peers.json")

# AmneziaWG: on when GVPN_AWG_PORT is set (install-stealth.sh writes it).
AWG_IFACE = os.environ.get("GVPN_AWG_IFACE", "awg0")
AWG_PORT = os.environ.get("GVPN_AWG_PORT", "")
AWG_NETWORK = ipaddress.ip_network(os.environ.get("GVPN_AWG_NETWORK", "10.67.0.0/16"))
AWG_PARAMS = {k: int(os.environ[f"GVPN_AWG_{k.upper()}"])
              for k in ("jc", "jmin", "jmax", "s1", "s2", "h1", "h2", "h3", "h4")
              if os.environ.get(f"GVPN_AWG_{k.upper()}", "").isdigit()}

# VLESS + Reality: on when GVPN_REALITY_PUBLIC_KEY is set.
REALITY_PORT = int(os.environ.get("GVPN_REALITY_PORT", "443"))
REALITY_PUBLIC_KEY = os.environ.get("GVPN_REALITY_PUBLIC_KEY", "")
REALITY_PRIVATE_KEY = os.environ.get("GVPN_REALITY_PRIVATE_KEY", "")
REALITY_SHORT_ID = os.environ.get("GVPN_REALITY_SHORT_ID", "")
REALITY_SNI = os.environ.get("GVPN_REALITY_SNI", "www.microsoft.com")
REALITY_USERS = os.environ.get("GVPN_REALITY_USERS", "/var/lib/gvpn-agent/xray/reality.json")
XRAY = os.environ.get("GVPN_XRAY", "/usr/local/bin/xray")
XRAY_API = os.environ.get("GVPN_XRAY_API", "127.0.0.1:10085")
REALITY_TAG = "reality"
UUID_NAMESPACE = uuid.UUID("6f1e3c2a-5b7d-4e8f-9a0b-1c2d3e4f5a6b")

# A signed request older or newer than this is refused, so a captured
# request cannot be replayed later.
MAX_SKEW_SECONDS = 60

KEY_RE = re.compile(r"^[A-Za-z0-9+/]{43}=$")
LOCK = threading.Lock()
STARTED = time.time()


def sign(method: str, path: str, timestamp: str, body: bytes) -> str:
    """HMAC-SHA256 over method, path, timestamp and body, newline-joined."""
    message = b"\n".join([method.encode(), path.encode(), timestamp.encode(), body])
    return hmac.new(SECRET, message, hashlib.sha256).hexdigest()


def load_peers() -> dict:
    try:
        with open(STORE) as f:
            return json.load(f)
    except FileNotFoundError:
        return {}


def save_peers(peers: dict) -> None:
    # Write then rename: a crash mid-write never leaves a half-written store.
    tmp = STORE + ".tmp"
    with open(tmp, "w") as f:
        json.dump(peers, f)
    os.replace(tmp, STORE)


def wg(*args: str) -> str:
    return subprocess.run(["wg", *args], check=True, capture_output=True, text=True).stdout


def server_public_key() -> str:
    return wg("show", IFACE, "public-key").strip()


def apply_peer(public_key: str, address: str) -> None:
    wg("set", IFACE, "peer", public_key, "allowed-ips", f"{address}/32")


def next_free_address(peers: dict) -> str:
    used = set(peers.values())
    hosts = NETWORK.hosts()
    next(hosts)  # .1 is the server itself
    for host in hosts:
        if str(host) not in used:
            return str(host)
    raise RuntimeError("address pool exhausted")


def restore_all() -> None:
    """Re-apply every stored peer. wg0 (and awg0) start empty after a reboot."""
    for public_key, address in load_peers().items():
        apply_peer(public_key, address)
        if AWG_PORT:
            try:
                apply_awg_peer(public_key, address)
            except (subprocess.CalledProcessError, FileNotFoundError):
                pass


# ── AmneziaWG ─────────────────────────────────────────────────────────────

def awg(*args: str) -> str:
    return subprocess.run(["awg", *args], check=True, capture_output=True, text=True).stdout


def awg_address(address: str) -> str:
    """The wg0 address with the same offset inside the AmneziaWG network."""
    offset = int(ipaddress.ip_address(address)) - int(NETWORK.network_address)
    return str(AWG_NETWORK.network_address + offset)


def apply_awg_peer(public_key: str, address: str) -> None:
    awg("set", AWG_IFACE, "peer", public_key, "allowed-ips", f"{awg_address(address)}/32")


def awg_details(address: str) -> dict:
    return {"endpoint": f"{ENDPOINT}:{AWG_PORT}", "address": f"{awg_address(address)}/32", **AWG_PARAMS}


# ── VLESS + Reality (Xray) ────────────────────────────────────────────────

def reality_user(public_key: str) -> dict:
    """A phone's Xray user. Derived from its WireGuard public key, so the
    agent stores nothing new and a re-registration gets the same UUID."""
    return {
        "id": str(uuid.uuid5(UUID_NAMESPACE, public_key)),
        "email": hashlib.sha256(public_key.encode()).hexdigest()[:16],
        "flow": "xtls-rprx-vision",
    }


def reality_inbound(clients: list) -> dict:
    """The whole Reality inbound, as Xray reads it at start."""
    return {
        "tag": REALITY_TAG,
        "listen": "0.0.0.0",
        "port": REALITY_PORT,
        "protocol": "vless",
        "settings": {"clients": clients, "decryption": "none"},
        "streamSettings": {
            "network": "tcp",
            "security": "reality",
            "realitySettings": {
                "dest": f"{REALITY_SNI}:443",
                "serverNames": [REALITY_SNI],
                "privateKey": REALITY_PRIVATE_KEY,
                "shortIds": [REALITY_SHORT_ID],
            },
        },
        "sniffing": {"enabled": True, "destOverride": ["http", "tls", "quic"]},
    }


def write_reality_users(peers: dict) -> None:
    """The Reality inbound with every phone as a client, for Xray's next start."""
    inbound = {"inbounds": [reality_inbound([reality_user(k) for k in peers])]}
    tmp = REALITY_USERS + ".tmp"
    with open(tmp, "w") as f:
        json.dump(inbound, f)
    os.chmod(tmp, 0o644)
    os.replace(tmp, REALITY_USERS)


def xray_api(command: str, *args: str) -> str:
    """Runs `xray api <command>` and returns its output. Flags go before the
    positional arguments: Go's flag parsing stops at the first one, so a
    --server after them would be ignored and the call would go to the
    default port."""
    flags = [a for a in args if a.startswith("-")]
    rest = [a for a in args if not a.startswith("-")]
    done = subprocess.run([XRAY, "api", command, f"--server={XRAY_API}", *flags, *rest],
                          check=True, capture_output=True, timeout=10, text=True)
    return done.stdout


def add_reality_user(public_key: str) -> None:
    """Adds the phone to the running Xray without a restart."""
    # adu builds the whole inbound before it reads the users, so it needs the
    # same port and stream settings as the real one; a partial inbound fails
    # to build, and Xray only prints that and still exits 0.
    payload = {"inbounds": [reality_inbound([reality_user(public_key)])]}
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        json.dump(payload, f)
        path = f.name
    try:
        # Removing first makes a re-registration idempotent.
        try:
            xray_api("rmu", f"-tag={REALITY_TAG}", reality_user(public_key)["email"])
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired):
            pass
        out = xray_api("adu", path)
        if "Added 1 user" not in out:
            raise subprocess.CalledProcessError(0, "xray api adu", output=out, stderr=out)
    finally:
        os.unlink(path)


def remove_reality_user(public_key: str) -> None:
    try:
        xray_api("rmu", f"-tag={REALITY_TAG}", reality_user(public_key)["email"])
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired, FileNotFoundError):
        pass


def stealth_failed(way: str, error: Exception) -> None:
    """Notes in the journal why a Stealth way was left out of a registration."""
    detail = getattr(error, "stderr", None) or b""
    if isinstance(detail, bytes):
        detail = detail.decode(errors="replace")
    print(f"stealth {way} skipped: {error} {detail.strip()}", file=sys.stderr, flush=True)


def reality_details(public_key: str) -> dict:
    return {
        "host": ENDPOINT,
        "port": REALITY_PORT,
        "uuid": reality_user(public_key)["id"],
        "publicKey": REALITY_PUBLIC_KEY,
        "shortId": REALITY_SHORT_ID,
        "serverName": REALITY_SNI,
        "flow": "xtls-rprx-vision",
    }


def health() -> dict:
    rx = tx = active = 0
    now = time.time()
    for line in wg("show", IFACE, "dump").splitlines()[1:]:
        fields = line.split("\t")
        handshake, peer_rx, peer_tx = int(fields[4]), int(fields[5]), int(fields[6])
        rx += peer_rx
        tx += peer_tx
        # "Active" = handshake in the last 3 minutes. A count, never a list.
        if handshake and now - handshake < 180:
            active += 1
    with open("/proc/loadavg") as f:
        loads = [float(x) for x in f.read().split()[:3]]
    mem = {}
    with open("/proc/meminfo") as f:
        for line in f:
            key, value = line.split(":", 1)
            mem[key] = int(value.split()[0]) * 1024  # kB -> bytes
    disk = os.statvfs("/")
    with open("/proc/uptime") as f:
        machine_uptime = float(f.read().split()[0])
    return {
        "ok": True,
        "name": os.environ.get("GVPN_SERVER_NAME", "G Server"),
        "stealth": {"awg": bool(AWG_PORT and AWG_PARAMS), "reality": bool(REALITY_PUBLIC_KEY)},
        "peers": len(load_peers()),
        "active": active,
        "rxBytes": rx,
        "txBytes": tx,
        "load1": loads[0],
        "load5": loads[1],
        "load15": loads[2],
        "cpus": os.cpu_count(),
        "memTotal": mem.get("MemTotal", 0),
        "memAvailable": mem.get("MemAvailable", 0),
        "diskTotal": disk.f_blocks * disk.f_frsize,
        "diskFree": disk.f_bavail * disk.f_frsize,
        "uptimeSeconds": int(time.time() - STARTED),
        "machineUptimeSeconds": int(machine_uptime),
        # Oldest first, one value per 15 minutes, 0 to 100.
        "history": list(HISTORY),
    }


def activity() -> dict:
    """Each peer's public key and last handshake (Unix seconds, 0 = never).

    For the broker's idle cleanup only. Keys, never addresses or traffic.
    """
    last = {}
    for line in wg("show", IFACE, "dump").splitlines()[1:]:
        fields = line.split("\t")
        last[fields[0]] = int(fields[4])
    # A phone on Stealth shakes hands on awg0 instead: the later of the two counts.
    if AWG_PORT:
        try:
            for line in awg("show", AWG_IFACE, "dump").splitlines()[1:]:
                fields = line.split("\t")
                last[fields[0]] = max(last.get(fields[0], 0), int(fields[4]))
        except (subprocess.CalledProcessError, FileNotFoundError):
            pass
    return {"peers": [{"publicKey": k, "lastHandshake": v} for k, v in last.items()]}


class Handler(BaseHTTPRequestHandler):
    server_version = "gvpn-agent"
    sys_version = ""

    def log_message(self, *_args) -> None:
        # Deliberately silent: the default handler logs every client IP.
        pass

    def _reply(self, status: int, payload: dict) -> None:
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _authorised(self, body: bytes) -> bool:
        timestamp = self.headers.get("X-GVPN-Time", "")
        signature = self.headers.get("X-GVPN-Sig", "")
        if not timestamp.isdigit() or abs(time.time() - int(timestamp)) > MAX_SKEW_SECONDS:
            return False
        expected = sign(self.command, self.path, timestamp, body)
        return hmac.compare_digest(expected, signature)

    def _body(self) -> bytes:
        length = int(self.headers.get("Content-Length", "0") or 0)
        return self.rfile.read(min(length, 4096)) if length else b""

    def do_GET(self) -> None:
        if not self._authorised(b""):
            return self._reply(401, {"error": "unauthorised"})
        if self.path == "/health":
            return self._reply(200, health())
        if self.path == "/peers/activity":
            return self._reply(200, activity())
        self._reply(404, {"error": "not found"})

    def do_POST(self) -> None:
        body = self._body()
        if not self._authorised(body):
            return self._reply(401, {"error": "unauthorised"})
        if self.path != "/peers":
            return self._reply(404, {"error": "not found"})
        try:
            public_key = json.loads(body or b"{}").get("publicKey", "")
        except json.JSONDecodeError:
            return self._reply(400, {"error": "bad json"})
        if not KEY_RE.match(public_key):
            return self._reply(400, {"error": "bad public key"})
        with LOCK:
            peers = load_peers()
            # Idempotent: the same phone asking twice gets the same address.
            address = peers.get(public_key) or next_free_address(peers)
            peers[public_key] = address
            apply_peer(public_key, address)
            save_peers(peers)
            stealth = {}
            # Stealth is extra: a failure there never fails the registration.
            if AWG_PORT and AWG_PARAMS:
                try:
                    apply_awg_peer(public_key, address)
                    stealth["awg"] = awg_details(address)
                except (subprocess.CalledProcessError, FileNotFoundError) as e:
                    stealth_failed("awg", e)
            if REALITY_PUBLIC_KEY:
                try:
                    write_reality_users(peers)
                    add_reality_user(public_key)
                    stealth["reality"] = reality_details(public_key)
                except (OSError, subprocess.CalledProcessError, subprocess.TimeoutExpired) as e:
                    stealth_failed("reality", e)
        self._reply(200, {
            "address": f"{address}/32",
            "serverPublicKey": server_public_key(),
            "endpoint": f"{ENDPOINT}:{PORT}",
            "dns": DNS,
            "allowedIps": "0.0.0.0/0, ::/0",
            **stealth,
        })

    def do_DELETE(self) -> None:
        body = self._body()
        if not self._authorised(body):
            return self._reply(401, {"error": "unauthorised"})
        prefix = "/peers/"
        if not self.path.startswith(prefix):
            return self._reply(404, {"error": "not found"})
        # Keys contain '/' and '+', so the caller URL-safe base64s them.
        try:
            public_key = base64.b64encode(base64.urlsafe_b64decode(self.path[len(prefix):])).decode()
        except (ValueError, binascii.Error):
            return self._reply(400, {"error": "bad public key"})
        with LOCK:
            peers = load_peers()
            if peers.pop(public_key, None) is not None:
                wg("set", IFACE, "peer", public_key, "remove")
                save_peers(peers)
                if AWG_PORT:
                    try:
                        awg("set", AWG_IFACE, "peer", public_key, "remove")
                    except (subprocess.CalledProcessError, FileNotFoundError):
                        pass
                if REALITY_PUBLIC_KEY:
                    remove_reality_user(public_key)
                    try:
                        write_reality_users(peers)
                    except OSError:
                        pass
        self._reply(200, {"removed": True})


# ── 24-hour load history ────────────────────────────────────────────────
# How busy the server was, every 15 minutes for the last 24 hours (96
# samples), as a share of the CPUs. Saved beside the peer store so a restart
# keeps the chart. Numbers only: nothing about any phone.

HISTORY_FILE = os.path.join(os.path.dirname(STORE), "load-history.json")
SAMPLE_SECONDS = 15 * 60
HISTORY_LEN = 96
HISTORY: list = []


def busy_now() -> int:
    with open("/proc/loadavg") as f:
        load = float(f.read().split()[0])
    return max(0, min(100, round(load / (os.cpu_count() or 1) * 100)))


def sample_forever() -> None:
    global HISTORY
    try:
        with open(HISTORY_FILE) as f:
            HISTORY = [int(x) for x in json.load(f)][-HISTORY_LEN:]
    except (OSError, ValueError, TypeError):
        HISTORY = []
    while True:
        HISTORY = (HISTORY + [busy_now()])[-HISTORY_LEN:]
        try:
            tmp = HISTORY_FILE + ".tmp"
            with open(tmp, "w") as f:
                json.dump(HISTORY, f)
            os.replace(tmp, HISTORY_FILE)
        except OSError:
            pass
        time.sleep(SAMPLE_SECONDS)


def main() -> None:
    os.makedirs(os.path.dirname(STORE), exist_ok=True)
    restore_all()
    threading.Thread(target=sample_forever, daemon=True).start()
    ThreadingHTTPServer(("0.0.0.0", LISTEN), Handler).serve_forever()


if __name__ == "__main__":
    main()
