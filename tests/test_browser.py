"""Renders the page in Chromium with hostile client and source names and checks that
they show as text and run nothing. Needs playwright (skipped without it)."""
import threading

import pytest

pw = pytest.importorskip("playwright.sync_api")
from werkzeug.serving import make_server  # noqa: E402

HOSTILE = ["<img/src/onerror=window.__xss=1>", 'x"onmouseover="window.__xss=2"x']


@pytest.fixture
def server(hostile_app_module):
    srv = make_server("127.0.0.1", 0, hostile_app_module.app, threaded=True)
    t = threading.Thread(target=srv.serve_forever, daemon=True)
    t.start()
    yield "http://127.0.0.1:%d/" % srv.server_port
    srv.shutdown()


def test_hostile_names_render_as_text(server):
    with pw.sync_playwright() as p:
        b = p.chromium.launch()
        page = b.new_page()
        page.goto(server)
        page.wait_for_selector("#client-tbody .client-row")
        page.wait_for_timeout(2500)  # /sync and a few /data polls, so resolved names are shown
        page.click("label.expand")   # detail rows too
        page.wait_for_timeout(500)
        # Fire mouseover on every element of both tables: an injected onmouseover would run.
        page.evaluate("""() => document.querySelectorAll('#client-tbody *, #src-tbody *')
            .forEach(el => el.dispatchEvent(new MouseEvent('mouseover', {bubbles: true})))""")
        res = page.evaluate("""() => ({
            xss: window.__xss === undefined ? null : window.__xss,
            injected_img: document.querySelectorAll('#client-tbody img, #src-tbody img').length,
            injected_handlers: document.querySelectorAll('[onmouseover],[onerror]').length,
            text: document.body.innerText})""")
        b.close()
    assert res["xss"] is None
    assert res["injected_img"] == 0
    assert res["injected_handlers"] == 0
    for name in HOSTILE:
        assert name in res["text"]
