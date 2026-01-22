# OpenCode (Arch + AUR) Docker setup

Lightweight local-dev container running Arch Linux with OpenCode and GitHub CLI.

## Container environment

- **OS**: Arch Linux
- **Tools**: `opencode-bin` (AUR), `gh` (GitHub CLI), `base-devel`, `git`, `openssh`

## Local directories

These are expected relative to where you run `docker compose`:

| Local | Container | Purpose |
|-------|-----------|---------|
| `./dev/` | `/home/opencode/dev/` | Repos and projects |
| `./config/` | `/home/opencode/.config/opencode/` | OpenCode configuration |
| `./ssh/` | `/home/opencode/.ssh/` | SSH keys (add pub key to GitHub for auth) |

On container start, SSH keys are auto-generated if missing:

- `./ssh/id_ed25519`
- `./ssh/id_ed25519.pub`

**Permission fix:** If mounted directories have incorrect ownership (e.g., created by root), the entrypoint automatically fixes permissions and prints a warning.

## First-time setup

Create a `.env` file to match your host UID/GID:

```bash
echo "OPENCODE_UID=$(id -u)" > .env
echo "OPENCODE_GID=$(id -g)" >> .env
```

Then run:

```bash
docker compose up --build
```

## Access

Open: `http://localhost:4096`

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `OPENCODE_PORT` | `4096` | Server port |
| `OPENCODE_HOSTNAME` | `0.0.0.0` | Bind address inside container |
| `OPENCODE_SERVER_PASSWORD` | - | Set for authentication |
| `OPENCODE_SERVER_USERNAME` | `opencode` | Username for auth |
| `OPENCODE_UID` | `1000` | Container user ID |
| `OPENCODE_GID` | `1000` | Container group ID |
| `OPENCODE_DEV_DIR` | `./dev` | Dev workspace mount |
| `OPENCODE_CONFIG_DIR` | `./config` | Config mount |
| `OPENCODE_SSH_DIR` | `./ssh` | SSH keys mount |

## Build manually

```bash
docker build -t opencode-arch:serve .
docker run -it --rm \
  -p 127.0.0.1:4096:4096 \
  -v "$(pwd)/dev:/home/opencode/dev" \
  -v "$(pwd)/config:/home/opencode/.config/opencode" \
  -v "$(pwd)/ssh:/home/opencode/.ssh" \
  opencode-arch:serve
```
