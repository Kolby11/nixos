# Development workstation setup

After restoring the brain and project checkouts, run `./setup-dev all` from the NixOS configuration checkout. On a configured workstation, `setup-dev embody`, `setup-dev hq`, `setup-dev godot` and `setup-dev roblox` can be run separately. The script reuses existing files, Docker volumes and installed dependencies. The normal Home Manager package list includes the development tools.

## Local services

| Service | Address |
| --- | --- |
| Embody web | http://127.0.0.1:5173 |
| Embody API | http://127.0.0.1:8080/health |
| PostgREST | http://127.0.0.1:3000 |
| HQ dashboard | http://127.0.0.1:4321 |
| Vaultwarden | http://127.0.0.1:8222 |
| n8n | http://127.0.0.1:5678 |

Use `setup-dev embody` to start the full local stack with loopback-only ports. Use `setup-dev embody --build` after changing backend code to rebuild the container image. The project keeps its original Docker Compose file. The override in this directory restricts the published development ports. The ComfyUI model runtime remains optional.

The web and HQ development servers run as user services. Use `systemctl --user status embody-web hq-crm` to inspect them and `systemctl --user stop embody-web hq-crm` to stop them. To stop the Docker services while preserving their volumes, run from Embody:

```sh
docker compose -f docker-compose.yml -f "$HOME/.config/nixos/development/embody-compose.yml" stop
```

Roblox Studio opens through Vinegar. The installer uses the Rojo release matching the installed CLI, verifies its SHA-256 digest and places the plugin in Studio's Wine prefix. Studio needs a Roblox account sign-in and the **Studio as MCP server** setting enabled before live editing by assistants works. The local place builds are under `roblox-kit/games/<game>/build/`. Godot C# projects can be opened with `godot-mono --editor --path <project-folder>`.

## Credential storage and recovery

Use `dev-secrets` to keep application credential files encrypted with [age](https://age-encryption.org/). The decryption identity is stored separately from Nix expressions at `~/.config/dev-secrets/identity.agekey`, with user-only permissions. Ciphertext is under `~/.config/dev-secrets/encrypted/`. Keep the identity in your password manager or a secure offline backup. This NixOS repository is public, so it only contains setup code and dependencies.

Runtime files are materialized with mode `0600` in gitignored application locations. For example, after editing the Embody environment file locally, update its encrypted copy with:

```sh
dev-secrets seal embody-env ~/projects/embody/.env
dev-secrets seal embody-web-env ~/projects/embody/web/.env
dev-secrets seal hq-local ~/projects/hq/crm/local.json
```

On another machine, restore the encrypted files and identity together through a secure transfer (use `umask 077` for file creation), then run `setup-dev all`. Existing runtime credentials are preserved. `dev-secrets materialize` refuses to overwrite an existing destination.

The brain's `desktop-dev-secrets` dataset can back up this directory through the encrypted rclone remote once configured. It is separate from the laptop's original backups. Keep the existing laptop Embody `.env`, database dump and vault data together for recovery: existing encrypted database values depend on the original secret. The fresh local development credentials generated here cannot decrypt old application records. Restore the original environment and database before using the recovered instance. External AI provider keys can be supplied through Embody's Integrations page or in its local environment. The HQ Embody import also requires an authenticated Embody JWT. Never paste secrets into chat or add them to a commit.
