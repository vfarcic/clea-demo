# clea-demo

Claude Code driving a SECO Clea 2.0 fleet. The Clea MCP server (`clea` in `.mcp.json`) manages devices that already exist; it cannot register one.

## The eval kit

- SECO SOM-SMARC-QCS6490 (E81), Clea OS 5.0.20 (scarthgap), on the LAN as `seco-qcs6490-e81.local` (was `10.0.0.44`).
- `ssh root@seco-qcs6490-e81.local` logs in with no password (the image allows empty passwords).
- Agent stack: `astarte-message-hub` (gRPC on 127.0.0.1:50051) and `edgehog-device-runtime` on top of it. Until the hub is configured it restart-loops and the runtime logs `127.0.0.1:50051 ... Connection refused`.
- OTA: RAUC with A/B root filesystems (`rauc status`).

## Registering the device

Registration needs four values: `realm` (`viktorfarcic`), `device_id`, `pairing_url` and `credentials_secret`. The console's **Provisioning → One-Click → Register Device in Data Orchestrator** produces them; no MCP tool and no published API does.

The device-side "One-Click" is a file drop: a systemd path unit watches `/root/Downloads/config.toml`. `/usr/bin/message-hub-config-import.sh` checks the four keys, merges them into `/etc/message-hub/config.toml` (keeping a `.bak`) and restarts `astarte-message-hub`. A file missing any key is renamed `config.toml.invalid-<timestamp>`.

So once the user has the four values from the console, install them without a browser:

1. Write `config.toml` with the four keys locally, then `scp` it to `root@seco-qcs6490-e81.local:/root/Downloads/config.toml`. Don't print `credentials_secret` in the conversation.
2. Watch `journalctl -u astarte-message-hub -u edgehog-device-runtime -f` until the connection errors stop.
3. Confirm through MCP: `list_astarte_devices`, then `diagnose_device_connectivity`.

`config.toml` carries a credential: never commit it, and don't reuse it for another physical device.
