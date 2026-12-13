import time

from conftest import load_app


def wait_for_names(mod, client, want, timeout=5):
    deadline = time.monotonic() + timeout
    while True:
        rows = client.get("/data").get_json()["clients_parsed"]
        if all(r.get("host") for r in rows if r["addr"] in want) or time.monotonic() > deadline:
            return rows
        time.sleep(0.05)


def test_dashboard_page_renders(app_module):
    r = app_module.app.test_client().get("/")
    assert r.status_code == 200
    assert b"client-tbody" in r.data


def test_page_uses_no_cdn(app_module):
    html = app_module.app.test_client().get("/").data.decode()
    for host in ("cdn.jsdelivr.net", "code.jquery.com", "ticc-dash.org"):
        assert host not in html


def test_one_row_per_address(app_module):
    c = app_module.app.test_client()
    rows = wait_for_names(app_module, c, {"192.0.2.10", "2001:db8::10"})
    assert [r["addr"] for r in rows] == ["192.0.2.10", "2001:db8::10", "192.0.2.20"]
    assert len({r["addr"] for r in rows}) == len(rows)  # unique keys (issue #7)
    by = {r["addr"]: r for r in rows}
    assert by["192.0.2.10"]["host"] == by["2001:db8::10"]["host"] == "nas.example"
    assert by["192.0.2.20"]["NTP"] == "15" and by["192.0.2.20"]["Drop"] == "2"


def test_resolve_names_off(monkeypatch):
    mod = load_app(monkeypatch, CHRONY_RESOLVE_NAMES="false")
    rows = mod.app.test_client().get("/data").get_json()["clients_parsed"]
    assert rows and all(r["host"] == "" for r in rows)


def test_chronyc_failure_is_reported_not_500(monkeypatch):
    mod = load_app(monkeypatch, FAKE_CHRONYC_FAIL="1")
    r = mod.app.test_client().get("/data")
    assert r.status_code == 200
    body = r.get_json()
    assert body["count"] == 0 and body["error"]


def test_sync_status(app_module):
    body = app_module.app.test_client().get("/sync").get_json()
    assert body["tracking"]["ref_name"] == "PPS"
    assert [s["name"] for s in body["sources"]] == ["PPS", "192.0.2.1"]


def test_debugger_is_off_by_default(app_module):
    src = open(app_module.__file__).read()
    assert "debug=True" not in src


def test_footer_shows_version_and_links(app_module):
    html = app_module.app.test_client().get("/").data.decode()
    assert 'class="site-footer"' in html
    assert "ticc-dash " + app_module.__version__ in html
    for link in ("https://github.com/luuvasara/ticc-dash/security/advisories/new",
                 "https://github.com/luuvasara/ticc-dash/blob/main/CHANGELOG.md",
                 "https://github.com/anoniemerd"):
        assert 'href="%s" target="_blank" rel="noopener"' % link in html
