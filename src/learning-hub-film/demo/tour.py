"""
Drive the real Learning Hub (SmartDocs, devlearn) through the demo tour and record it.

Design notes
------------
* Wall-clock alignment. Each beat owns a fixed slot from narration.json. After a beat's actions
  the script waits until that slot ends, so variance in page-render time is absorbed inside the
  beat instead of accumulating as drift against the narration.
* Warm-up pass. SmartDocs renders on demand, so the first hit on a page is the slow one. The tour
  is run once without recording to warm the server, then again with recording.
* The recording captures the page viewport only — no browser chrome, no bookmarks bar, no taskbar.

Usage:  python tour.py warm     |     python tour.py record
"""
import json
import pathlib
import sys
import time

from playwright.sync_api import sync_playwright

HERE = pathlib.Path(__file__).parent
VIDEO = HERE / "video"
BASE = "http://localhost:5280"
SPEC = json.loads((HERE / "narration.json").read_text(encoding="utf-8"))
SLOT = {b["id"]: (b["from"], b["to"]) for b in SPEC["beats"]}

RECORD = len(sys.argv) > 1 and sys.argv[1] == "record"


class Tour:
    def __init__(self, page):
        self.p = page
        self.t0 = time.monotonic()

    def until(self, sec: float):
        """Hold until `sec` seconds after tour start."""
        while True:
            d = self.t0 + sec - time.monotonic()
            if d <= 0:
                return
            self.p.wait_for_timeout(min(d, 0.2) * 1000)

    def beat_end(self, beat_id: str):
        end = SLOT[beat_id][1]
        over = time.monotonic() - self.t0 - end
        if over > 0.15:
            print(f"    ! beat '{beat_id}' overran its slot by {over:.1f}s")
        self.until(end)

    def glide(self, to_y: int, ms: int = 1400):
        """A single slow scroll — one deliberate move per beat.

        The PAGE does not scroll. SmartDocs renders the article inside an inner
        `main.content` container, so scrolling `document.scrollingElement` is a silent
        no-op — the tour appears to work while nothing actually moves.
        """
        self.p.evaluate(
            """([y, ms]) => {
                const pick = () => {
                  const m = document.querySelector('main.content');
                  if (m && m.scrollHeight > m.clientHeight + 40) return m;
                  for (const el of document.querySelectorAll('main, div, section')) {
                    const s = getComputedStyle(el);
                    if ((s.overflowY === 'auto' || s.overflowY === 'scroll')
                        && el.scrollHeight > el.clientHeight + 40 && el.clientHeight > 200) return el;
                  }
                  return document.scrollingElement || document.documentElement;
                };
                const el = pick();
                const from = el.scrollTop;
                const max = Math.max(0, el.scrollHeight - el.clientHeight);
                const dist = Math.min(y, max) - from;
                const t0 = performance.now();
                return new Promise(res => {
                  function step(now){
                    const k = Math.min(1, (now - t0) / ms);
                    const e = k < .5 ? 2*k*k : -1 + (4 - 2*k)*k;   // easeInOutQuad
                    el.scrollTop = from + dist * e;
                    k < 1 ? requestAnimationFrame(step) : res();
                  }
                  requestAnimationFrame(step);
                });
            }""",
            [to_y, ms],
        )

    def click_text(self, selector: str, text: str, timeout: int = 8000) -> bool:
        try:
            self.p.locator(selector).filter(has_text=text).first.click(timeout=timeout)
            return True
        except Exception as e:  # a missing node must not abort the tour
            print(f"    ! click '{text}' failed: {type(e).__name__}")
            return False

    def click_nav(self, text: str, timeout: int = 6000) -> bool:
        """Click a link INSIDE the sidebar only.

        The header brand is an <a> whose text is literally 'Learning Hub', so an unscoped
        text match silently navigates home instead of opening the article.
        """
        try:
            self.p.locator(".sidebar a").filter(has_text=text).first.click(timeout=timeout)
            return True
        except Exception as e:
            print(f"    ! nav '{text}' failed: {type(e).__name__}")
            return False

    def click_card(self, text: str, timeout: int = 6000) -> bool:
        """Click a card on the Explore grid — more legible on screen than a sidebar row."""
        for sel in (".card", "article", "a"):
            try:
                self.p.locator(f"main {sel}").filter(has_text=text).first.click(timeout=timeout)
                return True
            except Exception:
                continue
        print(f"    ! card '{text}' not found")
        return False

    def open_section(self, label: str) -> bool:
        """Sidebar sections are <details><summary>. Open by clicking the summary."""
        try:
            s = self.p.locator(".sidebar summary").filter(has_text=label).first
            s.scroll_into_view_if_needed(timeout=4000)
            s.click(timeout=6000)
            self.p.wait_for_timeout(500)
            return True
        except Exception as e:
            print(f"    ! open_section '{label}' failed: {type(e).__name__}")
            return False

    def dismiss_overlay(self) -> bool:
        """Close any modal that is swallowing pointer events.

        The notifications panel installs a `.notify-backdrop` that intercepts every click and
        does NOT respond to Escape. A missed dismissal is silent and catastrophic: each later
        beat then burns its whole slot on click timeouts, and the tour drifts minutes late.
        """
        for _ in range(3):
            if self.p.locator(".notify-backdrop").count() == 0:
                return True
            for sel in (".notify-close", ".notify-backdrop"):
                try:
                    self.p.locator(sel).first.click(timeout=1500, force=True)
                    self.p.wait_for_timeout(250)
                    break
                except Exception:
                    continue
        if self.p.locator(".notify-backdrop").count():
            print("    ! overlay still blocking after 3 attempts")
            return False
        return True


def run(page, page_created: float) -> float:
    t = Tour(page)
    page.goto(f"{BASE}/explore", wait_until="networkidle", timeout=120000)

    # Start in a genuinely dark theme so the Sandstone switch later is a real before/after.
    #
    # Two traps here. The site's own default leaves the BODY white and only darkens the header,
    # so probing document.body luminance always reads "light" and flips the theme the wrong way.
    # The theme is persisted in localStorage under `lh-theme`; setting it directly and reloading
    # is deterministic, and means the viewer never sees the setup happen.
    page.evaluate("localStorage.setItem('lh-theme','darkly')")
    page.reload(wait_until="networkidle", timeout=120000)
    page.wait_for_timeout(1600)
    hdr = page.evaluate("getComputedStyle(document.querySelector('header')).backgroundColor")
    print(f"    start theme: header={hdr} (expect dark)")
    t.t0 = time.monotonic()
    trim = t.t0 - page_created

    # ── OPEN ────────────────────────────────────────────────────────────────
    # 1 — problem: the library at rest
    print("  beat problem")
    t.glide(320, 2400)
    t.beat_end("problem")

    # 2 — the promise: back to the hero
    print("  beat promise")
    t.glide(0, 1500)
    t.beat_end("promise")

    # 3 — an AI that thinks WITH you
    print("  beat withyou")
    t.glide(180, 1600)
    t.beat_end("withyou")

    # ── GATHER ──────────────────────────────────────────────────────────────
    # 4 — your sources, then the dashboard filters
    print("  beat gather")
    t.click_card("Technology learning source catalog", timeout=3000)
    page.wait_for_timeout(1600)
    t.glide(820, 2200)
    t.click_text("button", "Explore")
    page.wait_for_timeout(1100)
    t.click_text(".chip", "Conferences & Events")
    page.wait_for_timeout(1000)
    t.click_text(".chip", "Technologies")
    page.wait_for_timeout(1000)
    t.click_text(".chip", "All")
    t.beat_end("gather")

    # 5 — an entire conference, scraped and analysed
    print("  beat conference")
    t.open_section("CONFERENCES & EVENTS")
    t.open_section("Build 2026")
    t.open_section("General And Keynotes")
    page.wait_for_timeout(500)
    for name in ("KEY01", "DEM375", "LIVE101"):
        if t.click_nav(name, timeout=3000):
            break
    page.wait_for_timeout(2000)
    t.glide(760, 3000)
    t.beat_end("conference")

    # ── KEEP ────────────────────────────────────────────────────────────────
    # 6 — evidence: the source sits under the claim it supports
    print("  beat evidence")
    t.click_text("button", "Explore")
    page.wait_for_timeout(1000)
    t.click_card("Optimizing the frontier performance curve", timeout=3000)
    page.wait_for_timeout(1800)
    t.glide(520, 2600)
    t.beat_end("evidence")

    # 7 — what is new arrives in bold, and the bell tells you it landed
    print("  beat bold")
    t.open_section("NEWS & UPDATES")
    page.wait_for_timeout(1300)
    try:
        page.click("button[title='Notifications']", timeout=3000)
        page.wait_for_timeout(1400)
    except Exception as e:
        print(f"    ! notifications panel failed: {type(e).__name__}")
    t.dismiss_overlay()
    t.beat_end("bold")

    # ── ENRICH ──────────────────────────────────────────────────────────────
    # 8 — any subject: breadth proved in colour rather than claimed in a label.
    # Technologies is only an example; the Paris travel article carries 75 photographs, and
    # seeing them under the same chrome is what makes "any subject" land.
    print("  beat subjects")
    t.open_section("CULTURE & TRAVEL")
    page.wait_for_timeout(900)
    t.click_nav("Visita Culturale a Parigi", timeout=4000)
    page.wait_for_timeout(1700)
    t.glide(2620, 1600)       # straight past the contents block to the first photograph
    t.glide(5600, 5000)       # then a long, slow pass through the gallery
    t.beat_end("subjects")

    # 9 — the self-* run: travel down a full analysis, into its classified references
    print("  beat selfloop")
    t.click_text("button", "Explore")
    page.wait_for_timeout(900)
    t.click_card("Optimizing the frontier performance curve", timeout=3000)
    page.wait_for_timeout(1600)
    t.glide(1500, 4000)
    page.wait_for_timeout(300)
    t.glide(2400, 3000)
    t.beat_end("selfloop")

    # ── LEARN IN CONTEXT ────────────────────────────────────────────────────
    # 10 — ideas challenged and developed with you
    print("  beat ideas")
    t.click_text("button", "Explore")
    page.wait_for_timeout(900)
    t.click_text(".chip", "Ideas & Projects")
    page.wait_for_timeout(1200)
    t.click_card("The thing you didn't know to look for", timeout=3000)
    page.wait_for_timeout(1600)
    t.glide(650, 2400)
    t.beat_end("ideas")

    # 11 — autonomy under a metadata risk gate; the Timeline makes change over time legible
    print("  beat autonomy")
    t.click_text("button", "Timeline")
    page.wait_for_timeout(2000)
    t.glide(560, 3200)
    page.wait_for_timeout(300)
    t.glide(1300, 3200)
    t.beat_end("autonomy")

    # ── THINK AHEAD ─────────────────────────────────────────────────────────
    # 12 — the Hub notices: the dated stream of new analyses
    print("  beat notices")
    t.click_text("button", "Explore")
    page.wait_for_timeout(800)
    t.open_section("NEWS & UPDATES")
    t.beat_end("notices")

    # 13 — completely yours: hub settings decide what is even shown
    print("  beat yours")
    page.click("button[title='Preferences and about']")
    page.wait_for_timeout(2400)
    t.beat_end("yours")

    # 14 — renders live, no build: the theme switch lands instantly, with nothing rebuilt
    print("  beat live")
    try:
        target = None
        for s in page.locator("select").all():
            if any("Sandstone" in o for o in s.locator("option").all_inner_texts()):
                target = s
                break
        if target is None:
            raise RuntimeError("no select offers Sandstone")
        target.select_option(label="Sandstone", timeout=5000)
    except Exception as e:
        print(f"    ! Sandstone select failed: {type(e).__name__}: {e}")
    page.wait_for_timeout(1500)
    hdr = page.evaluate("getComputedStyle(document.querySelector('header')).backgroundColor")
    print(f"    after Sandstone: header={hdr}")
    page.keyboard.press("Escape")
    t.beat_end("live")

    # ── CLOSE ───────────────────────────────────────────────────────────────
    # 15 — the five moves, in the light
    print("  beat close")
    page.wait_for_timeout(400)
    t.glide(0, 1600)
    t.beat_end("close")
    page.wait_for_timeout(300)
    return trim


def main():
    with sync_playwright() as pw:
        browser = pw.chromium.launch(
            headless=False,
            args=["--window-position=0,0", "--window-size=1600,940", "--hide-scrollbars"],
        )
        ctx_args = {"viewport": {"width": 1920, "height": 1080}, "device_scale_factor": 1}
        if RECORD:
            ctx_args["record_video_dir"] = str(VIDEO)
            ctx_args["record_video_size"] = {"width": 1920, "height": 1080}
        ctx = browser.new_context(**ctx_args)
        page = ctx.new_page()
        page_created = time.monotonic()
        print(("RECORDING" if RECORD else "WARM-UP") + " pass")
        trim = run(page, page_created)
        print(f"TRIM_OFFSET={trim:.2f}")
        path = page.video.path() if RECORD else None
        ctx.close()
        browser.close()
        if path:
            print("video:", path)
            (VIDEO / "trim_offset.txt").write_text(f"{trim:.2f}", encoding="utf-8")


if __name__ == "__main__":
    main()
