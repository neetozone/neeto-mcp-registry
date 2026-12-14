"""Validate all listings before authenticating or publishing any of them."""

import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import quote
from urllib.request import urlopen

REGISTRY = "https://registry.modelcontextprotocol.io/v0.1/servers"
OFFICIAL = "io.modelcontextprotocol.registry/official"


def latest(name):
    url = f"{REGISTRY}/{quote(name, safe='')}/versions/latest?include_deleted=true"
    try:
        with urlopen(url, timeout=30) as response:
            record = json.load(response)
    except HTTPError as error:
        if error.code == 404 and json.load(error).get("status") == 404:
            return None
        raise

    metadata = record["_meta"][OFFICIAL]
    if metadata["status"] != "active" or not metadata["isLatest"]:
        raise ValueError(f"{name}: check the listing status before publishing")
    return record["server"]


def version(server):
    value = server["version"]
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", value):
        raise ValueError(f"{server['name']}: expected a stable MAJOR.MINOR.PATCH version")
    parts = tuple(map(int, value.split(".")))
    if ".".join(map(str, parts)) != value:
        raise ValueError(f"{server['name']}: remove leading zeros from the version")
    return parts


def pending_listings():
    files = sorted(Path("servers").glob("*/server.json"))
    if not files:
        raise ValueError("No server configurations found")

    pending = []
    for path in files:
        print(f"Validating {path}", flush=True)
        if path.is_symlink() or path.parent.is_symlink():
            raise ValueError(f"{path}: expected a regular file")
        server = json.loads(path.read_text())
        name = f"com.neeto/{path.parent.name}"
        if server["name"] != name:
            raise ValueError(f"{path}: expected {name}")
        subprocess.run(["mcp-publisher", "validate", str(path)], check=True)
        candidate = version(server)
        current = latest(name)
        if current == server:
            print(f"Skipping {name} {server['version']} (already published)")
        elif current and candidate <= version(current):
            raise ValueError(f"{path}: increase version above {current['version']}")
        else:
            print(f"Pending {name} {server['version']}")
            pending.append((path, server))
    return pending


def login(token):
    reference = os.environ.get("MCP_SIGNING_KEY_REF", "")
    if not token or not reference.startswith("op://"):
        raise ValueError("Configure release-only 1Password access and MCP_SIGNING_KEY_REF")
    seed = subprocess.check_output(
        ["op", "read", reference], env={**os.environ, "OP_SERVICE_ACCOUNT_TOKEN": token}, text=True
    ).strip()
    if not re.fullmatch(r"[0-9a-fA-F]{64}", seed):
        raise ValueError("Expected a 64-character Ed25519 hex seed in 1Password")
    subprocess.run(
        ["mcp-publisher", "login", "dns", "--domain", "neeto.com"],
        env={**os.environ, "MCP_PRIVATE_KEY": seed},
        check=True,
    )


def publish(path, server):
    subprocess.run(["mcp-publisher", "publish", "--skip-existing", str(path)], check=True)
    for delay in (0, 2, 5, 10):
        time.sleep(delay)
        if latest(server["name"]) == server:
            print(f"Verified {server['name']} {server['version']} as active and latest")
            return
    raise ValueError(f"{path}: published listing does not match the Registry's latest record")


def run(mode):
    token = os.environ.pop("OP_SERVICE_ACCOUNT_TOKEN", None)
    if mode == "publish":
        if os.getenv("GH_BRANCH") != "main" or os.getenv("GH_PULL_REQUEST_NUMBER"):
            raise ValueError("Publishing requires a main branch build")
    elif mode != "validate":
        raise ValueError("Expected validate or publish")

    pending = pending_listings()
    if mode == "publish" and pending:
        login(token)
        for path, server in pending:
            publish(path, server)


if __name__ == "__main__":
    try:
        run(sys.argv[1])
    except (ValueError, KeyError, OSError, subprocess.CalledProcessError) as error:
        sys.exit(f"Registry check failed: {error}")
