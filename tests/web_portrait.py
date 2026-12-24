"""Run with Python Playwright, Chromium and a local Web release in build/web."""
import http.server
import shutil
import sys
import threading
import time
from functools import partial
from pathlib import Path

from playwright.sync_api import sync_playwright

# Observe the signal at the Web Audio destination without changing its gain.
PROBE = """
window.audioProbes = [];
const connect = AudioNode.prototype.connect;
AudioNode.prototype.connect = function(node, ...args) {
    if (node instanceof AudioDestinationNode) {
        const probe = this.context.createAnalyser();
        connect.call(this, probe);
        window.audioProbes.push(probe);
    }
    return connect.call(this, node, ...args);
};
"""
PEAK = """
async () => {
    let peak = 0;
    for (let i = 0; i < 20; i++) {
        await new Promise(resolve => setTimeout(resolve, 100));
        for (const probe of audioProbes) {
            const samples = new Float32Array(probe.fftSize);
            probe.getFloatTimeDomainData(samples);
            for (const sample of samples) peak = Math.max(peak, Math.abs(sample));
        }
    }
    return peak;
}
"""


def verify(page, url):
    errors = []

    def log(message):
        print(message.type, message.text, flush=True)
        if message.type == "error" or "ERROR:" in message.text:
            errors.append(message.text)

    page.on("console", log)
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.add_init_script(PROBE)
    start = time.monotonic()
    page.goto(url)
    page.wait_for_selector("#status", state="hidden", timeout=90000)
    print("Loader seconds", time.monotonic() - start, flush=True)

    def step(name, point=None, delay=2000):
        if point:
            # The 480 x 800 canvas is centered in a 390 x 844 portrait viewport.
            x, y = point
            page.touchscreen.tap(x * 390 / 480, 97 + y * 390 / 480)
        page.wait_for_timeout(delay)
        page.screenshot(path=f"/tmp/mobile-{name}.png")
        if name in ("muted", "unmuted", "map"):
            peak = page.evaluate(PEAK)
            print(name, "peak", peak, flush=True)
            assert (peak == 0) == (name == "muted"), (name, peak)

    step("menu", delay=4000)
    step("intro", (239, 503), 1200)
    step("map", (240, 745), 3500)
    step("audio", (55, 72))
    step("muted", (100, 530), 4000)
    step("unmuted", (100, 530), 4000)
    step("done", (235, 620))
    step("combat", (240, 670), 1600)
    step("block", (190, 648), 1000)
    step("reward", delay=7000)
    assert not errors, errors


if __name__ == "__main__":
    directory = Path(sys.argv[1] if len(sys.argv) > 1 else "build/web")
    assert (directory / "index.html").is_file()
    handler = partial(http.server.SimpleHTTPRequestHandler, directory=str(directory))
    with http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        with sync_playwright() as pw:
            browser = pw.chromium.launch(
                executable_path=shutil.which("chromium"),
                args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"],
            )
            page = browser.new_page(viewport={"width": 390, "height": 844}, has_touch=True)
            verify(page, f"http://127.0.0.1:{server.server_port}/index.html")
            browser.close()
        server.shutdown()
