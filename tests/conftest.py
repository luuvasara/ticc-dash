import importlib.util
import os
import pathlib
import socket
import sys

import pytest

HERE = pathlib.Path(__file__).resolve().parent
# TICC_APP points at another copy of ticc-dash.py, e.g. an older release for a control run.
APP_PATH = pathlib.Path(os.getenv("TICC_APP", HERE.parent / "ticc-dash.py"))

# Names the fake resolver returns for the fixture addresses (reverse DNS is controlled by
# whoever runs the client's network, so the hostile names stand for a hostile PTR record).
sys.path.insert(0, str(HERE / "bin"))
FAKE_PTR = {
    "192.0.2.10": "nas.example",
    "2001:db8::10": "nas.example",
    "192.0.2.20": "printer.example",
    "192.0.2.66": "<img/src/onerror=window.__xss=1>",
    "192.0.2.67": 'x"onmouseover="window.__xss=2"x',
}


def _fake_gethostbyaddr(ip):
    if ip in FAKE_PTR:
        return FAKE_PTR[ip], [], [ip]
    raise socket.herror(1, "Unknown host")


def load_app(monkeypatch, **env):
    monkeypatch.setenv("PATH", str(HERE / "bin") + os.pathsep + os.environ["PATH"])
    monkeypatch.setenv("CHRONY_USE_SUDO", "false")
    monkeypatch.setenv("GPSD_PORT", "1")  # nothing listens there: "gpsd not reachable"
    for k, v in env.items():
        monkeypatch.setenv(k, v)
    monkeypatch.setattr(socket, "gethostbyaddr", _fake_gethostbyaddr)
    spec = importlib.util.spec_from_file_location("ticc_dash_under_test", APP_PATH)
    mod = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = mod  # Flask finds static/ next to the module through this
    spec.loader.exec_module(mod)
    return mod


@pytest.fixture
def app_module(monkeypatch):
    return load_app(monkeypatch)


@pytest.fixture
def hostile_app_module(monkeypatch):
    return load_app(monkeypatch, FAKE_CHRONYC_HOSTILE="1")
