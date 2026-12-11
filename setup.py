import os
from setuptools import setup, Extension

build_abi3 = os.environ.get("CERTBOT_DNS_MULTI_ABI3") == "1"

install_requires = []
if not os.environ.get("SNAP_BUILD"):
    install_requires.extend(["certbot>=1.12.0", "acme>=1.12.0", "josepy>=1.1.0"])
else:
    install_requires.append("packaging")

setup(
    ext_modules=[
        Extension(
            "lego_bridge",
            [
                "certbot_dns_multi/_internal/bridge/main.go",
            ],
            define_macros=[("Py_LIMITED_API", "0x030B0000")] if build_abi3 else [],
            py_limited_api=build_abi3,
        )
    ],
    options={"bdist_wheel": {"py_limited_api": "cp311"}} if build_abi3 else {},
    install_requires=install_requires,
    setup_requires=["setuptools-golang"],
    build_golang={
        "root": (
            "github.com/alexzorin/certbot-dns-multi/certbot_dns_multi/"
            "_internal/bridge"
        ),
        "strip": False,
    },
)
