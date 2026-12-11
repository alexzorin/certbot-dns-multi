#!/usr/bin/env bash
set -euo pipefail

git config --global --add safe.directory /app

curl -fsSL "https://go.dev/dl/go$GO_VER.linux-$GOARCH.tar.gz" | tar -zx -C /usr/local/
export PATH="$PATH:/usr/local/go/bin"

python=/opt/python/cp311-cp311/bin/python
wheelhouse=$(mktemp -d)
CERTBOT_DNS_MULTI_ABI3=1 "$python" -m pip wheel /app --no-deps --wheel-dir "$wheelhouse"
auditwheel repair "$wheelhouse"/*-cp311-abi3-linux_*.whl --wheel-dir "$wheelhouse/repaired" --plat "$PY_PLAT"

wheels=("$wheelhouse"/repaired/*-cp311-abi3-manylinux*.whl)
[[ ${#wheels[@]} -eq 1 && -f ${wheels[0]} ]]
auditwheel show "${wheels[0]}"
"$python" -m pip install abi3audit
"$python" -m abi3audit --strict --report "${wheels[0]}"
cp "${wheels[0]}" /wheels/
