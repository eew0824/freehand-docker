set -eu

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
socat TCP4-LISTEN:8788,reuseaddr,fork TCP4:127.0.0.1:8787 &
relay=$!
env --default-signal=INT freehand web --port 8787 --no-open &
web=$!

cleanup() {
    kill -TERM "$relay" 2>/dev/null || true
    kill -INT "$web" 2>/dev/null || true
    wait || true
}
trap cleanup EXIT
trap 'exit 0' TERM INT
wait -n
