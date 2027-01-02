import tempfile
import unittest
from pathlib import Path
from build import PACKAGES, render


class ReleaseSite(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.source = Path(temp.name)
        self.site = self.source / "site"
        for folder in ("game/assets", "game/src", "docs", "site/assets"):
            (self.source / folder).mkdir(parents=True)
        (self.source / "game/src/run.gd").write_text('const MAPS = ["Beach","World Tour","Ice"]')
        for image in ("camera0", "camera1", "camera2", "camera3", "route0", "route2"):
            (self.source / f"game/assets/{image}.jpg").write_bytes(b"new preview")
        (self.source / "docs/new-car.png").write_bytes(b"screenshot")
        self.release = dict(tag_name="v1.2.3", draft=False, prerelease=False,
                            body="**New cars**\n* A <script> & a new road\n### Install\nSkip this",
                            assets=[dict(name=n, state="uploaded", size=20)
                                    for n in [*PACKAGES, "SHA256SUMS"]])

    def build(self, images=()):
        render(self.release, self.source, self.site, images)
        return (self.site / "index.html").read_text()

    def test_camera_previews_follow_exported_assets(self):
        self.assertNotIn("Far Chase", self.build())
        (self.source / "game/assets/camera4.jpg").write_bytes(b"wide")
        self.assertIn("Far Chase", self.build())
        self.assertEqual((self.site / "assets/camera4.jpg").read_bytes(), b"wide")

    def test_race_menu_tracks_the_stable_release(self):
        self.release["tag_name"] = "v0.9.5"
        self.assertNotIn("Race Against Computer", self.build())
        self.release["tag_name"] = "v0.9.6"
        html = self.build()
        self.assertIn("Drive → Solo Race → Play", html)
        self.assertIn("Drive → Race Against Computer", html)
        self.assertIn("face four rivals", html)
        (self.source / "game/src/grid_intro.gd").touch()
        html = self.build()
        self.assertIn("face three rivals", html)
        self.assertIn("Race three computer drivers", html)
        (self.source / "game/assets/ring.jpg").write_bytes(b"ring")
        self.assertIn('ring.jpg?v=v0.9.6', self.build())

    def test_095_cockpit_and_captions(self):
        self.release["tag_name"] = "v0.9.5"
        (self.source / "docs/creta-ii-dashboard.jpg").write_bytes(b"dashboard")
        html = self.build(["docs/creta-ii-dashboard.jpg"])
        self.assertIn("Creta II dashboard", html)
        capture = Path(__file__).parent / "v0.9.5/camera1.jpg"
        self.assertEqual((self.site / "assets/camera1.jpg").read_bytes(), capture.read_bytes())
        self.release["tag_name"] = "v0.9.6"
        self.build()
        self.assertEqual((self.site / "assets/camera1.jpg").read_bytes(), b"new preview")

    def test_daytime_preview_for_093(self):
        self.release["tag_name"] = "v0.9.3"
        (self.source / "game/assets/camera4.jpg").write_bytes(b"old sky")
        self.assertIn("Far Chase", self.build())
        self.assertEqual((self.site / "assets/camera4.jpg").read_bytes(),
                         Path(__file__).with_name("far-chase.jpg").read_bytes())

    def test_next_release_replaces_every_section(self):
        page = self.build(["docs/new-car.png"])
        self.assertIn("What’s new in v1.2.3", page)
        self.assertIn("New cars", page)
        self.assertEqual(page.count("https://prateekdubey.in/pulse.php"), 1)
        self.assertEqual(page.count('id="raceitup-pageviews"'), 1)
        self.assertIn(r"location.pathname.replace(/index\.html$/, '')", page)
        self.assertIn("credentials:'omit'", page)
        self.assertIn("session:''", page)
        self.assertIn("navigator.globalPrivacyControl", page)
        self.assertNotRegex(page, r"""<script[^>]*src=["'](?:https?:)?//""")
        self.assertIn("blue arrow", page)
        self.assertIn("car health", page)
        self.assertIn("&lt;script&gt; &amp;", page)
        self.assertNotIn("Skip this", page)
        for name in PACKAGES:
            self.assertIn("releases/download/v1.2.3/" + name, page)
        self.assertIn('route2.jpg?v=v1.2.3', page)
        self.assertIn('new-car.png?v=v1.2.3', page)
        self.assertEqual(page, self.build(["docs/new-car.png"]))
        self.release.update(tag_name="v1.2.4", body="Fixed sound")
        (self.source / "game/assets/camera0.jpg").write_bytes(b"replacement")
        page = self.build()
        self.assertNotIn("v1.2.3", page)
        self.assertNotIn("new-car.png", page)
        self.assertIn("Fixed sound", page)
        self.assertEqual((self.site / "assets/camera0.jpg").read_bytes(), b"replacement")

    def test_branding_is_independent_of_release_tag(self):
        page = self.build()
        self.assertIn('id="drive" src="assets/camera0.jpg?v=v1.2.3"', page)
        self.assertIn('property="og:image" content="https://raceitup.prateekdubey.in/assets/share.png', page)
        for name in ("wordmark.svg", "icon.svg", "favicon.ico", "apple-touch-icon.png", "share.png"):
            self.assertIn("assets/" + name + "?rev=", page)
            self.assertGreater((self.site / "assets" / name).stat().st_size, 0)
        self.assertIn("--riu-podium:", (self.site / "style.css").read_text())

    def test_previous_release_omits_new_guide_cleanly(self):
        self.release.update(tag_name="v0.8.4")
        page = self.build()
        self.assertNotIn("blue arrow", page)
        self.assertTrue(all(line == line.rstrip() for line in page.splitlines()))

    def test_handling_guide_tracks_the_release(self):
        self.release.update(tag_name="v0.8.5")
        self.assertNotIn("wet roads", self.build())
        self.release.update(tag_name="v0.8.6")
        self.assertIn("wet roads", self.build())

    def test_invalid_releases_do_not_publish(self):
        for change in [dict(prerelease=True), dict(draft=True), dict(tag_name="../bad"), dict(assets=[])]:
            with self.assertRaises(ValueError):
                render({**self.release, **change}, self.source, self.site, [])
        self.assertFalse((self.site / "index.html").exists())


if __name__ == "__main__":
    unittest.main()
