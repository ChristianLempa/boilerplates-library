"""Migrate and claim the first Mem0 account before opening a network listener."""

import os
import subprocess
import sys

import uvicorn
from fastapi.testclient import TestClient


def start():
    # Importing main initializes the memory store and reads the application DB.
    subprocess.run(["alembic", "upgrade", "head"], check=True)
    from main import app

    # Call the upstream API in-process. Even a container on the proxy network
    # cannot race the operator for the first admin account.
    with TestClient(app) as client:
        status = client.get("/auth/setup-status").raise_for_status()
        needs_setup = status.json()["needsSetup"]
        if sys.argv[1:] == ["bootstrap"]:
            if not needs_setup:
                raise SystemExit("Registration is closed. Sign in with the existing admin account.")
            client.post(
                "/auth/register",
                json={
                    "name": "Admin",
                    "email": os.environ["MEM0_ADMIN_EMAIL"],
                    "password": os.environ["MEM0_ADMIN_PASSWORD"],
                },
            ).raise_for_status()
            print("Admin registered. Start the stack and sign in to issue API keys.")
            return
        if needs_setup:
            raise SystemExit("No admin account. Run the private bootstrap command in README.md first.")

    uvicorn.run(app, host="0.0.0.0", port=8000)


if __name__ == "__main__":
    start()
