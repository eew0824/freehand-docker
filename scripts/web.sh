set -eu

port=${1:-8787}
if [[ ! $port =~ ^[1-9][0-9]{0,4}$ ]] || (( port > 65535 || port == 8788 )); then
    echo "WEB_PORT must be between 1 and 65535, excluding relay port 8788." >&2
    exit 1
fi

# Seed the shared home once. Keep the API key in the environment.
python - <<'PY'
import os
from freehand import session

settings = session.read_settings()
if not settings.keys() & {"provider", "model", "api_base", "api_key_env", "auth", "gateway", "connections"}:
    session.set_default_provider("openai-chat", {
        "api_base": "https://api.deepseek.com",
        "api_key_env": "DEEPSEEK_API_KEY",
        "model": os.environ["DEEPSEEK_MODEL"],
    })
PY

# Keep the browser and FreeHand on the same port for Host and Origin checks.
socat TCP4-LISTEN:8788,reuseaddr,fork "TCP4:127.0.0.1:$port" &
relay=$!
env --default-signal=INT freehand web --port "$port" --no-open &
web=$!

cleanup() {
    kill -TERM "$relay" 2>/dev/null || true
    kill -INT "$web" 2>/dev/null || true
    wait || true
}
trap cleanup EXIT
trap 'exit 0' TERM INT
wait -n
