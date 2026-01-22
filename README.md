# OpenCode (Arch + AUR) Docker setup

This is a lightweight local-dev container that installs `opencode-bin` from AUR on top of an Arch Linux base image.

## Local directories (mounted into the container)

These are expected relative to where you run `docker compose`:

- `./dev/` -> `/home/opencode/dev/`
- `./config/` -> `/home/opencode/.config/opencode/`
- `./ssh/` -> `/home/opencode/.ssh/`

On container start, SSH keys are auto-generated if missing:

- `./ssh/id_ed25519`
- `./ssh/id_ed25519.pub`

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
