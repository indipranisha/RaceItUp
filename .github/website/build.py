"""Render one complete GitHub release into a disposable gh-pages checkout."""
import hashlib
import json
import re
import shutil
import subprocess
import sys
from html import escape
from pathlib import Path
from string import Template
from urllib.parse import quote

HERE = Path(__file__).resolve().parent
NAME = "indipranisha/RaceItUp"
REPO = "https://github.com/" + NAME
VERSION = re.compile(r"v[0-9]+\.[0-9]+\.[0-9]+")
PACKAGES = {
    "RaceItUp-Setup.exe": ("Windows", "x64 · EXE"),
    "RaceItUp-macOS.zip": ("macOS", "Apple Silicon &amp; Intel · ZIP"),
    "RaceItUp-Linux-x86_64.tar.gz": ("Linux", "x86_64 · TAR.GZ"),
}


def stable(release):
    return (not release["draft"] and not release["prerelease"]
            and VERSION.fullmatch(release["tag_name"]))


def changed_images(release):
    def api(endpoint):
        return json.loads(subprocess.check_output(["gh", "api", f"repos/{NAME}/{endpoint}"]))

    previous = max((r for r in api("releases?per_page=100")
                    if stable(r) and r["published_at"] < release["published_at"]),
                   key=lambda r: r["published_at"], default=None)
    if not previous:
        return []
    diff = api(f"compare/{previous['tag_name']}...{release['tag_name']}")
    return sorted(f["filename"] for f in diff["files"] if f["status"] != "removed"
                  and re.fullmatch(r"docs/[a-zA-Z0-9 _-]+\.(?:png|jpe?g|webp)", f["filename"]))


def notes(body):
    # Render text only, including the titles of Markdown links. Leave installation
    # steps and contributor boilerplate on the full release page.
    blocks = []
    in_list = False
    for line in (body or "").splitlines():
        line = line.strip()
        if not line:
            continue
        if re.match(r"^#{1,6}\s+(install|fresh install|downloads?|upgrad|checksums?|new contributors|full changelog)", line, re.I):
            break
        if re.match(r"^(?:\*\*)?full changelog|^!\[", line, re.I):
            continue
        item = re.match(r"^(?:[-*+]|\d+\.)\s+", line)
        line = line[item.end():] if item else re.sub(r"^#+\s*", "", line)
        line = re.sub(r"\[([^]]+)\]\([^)]+\)", r"\1", line)
        line = line.replace("**", "").replace(chr(96), "").strip()
        if not line or line.lower() in ("what's new", "what’s new", "what's changed", "highlights"):
            continue
        if bool(item) != in_list:
            blocks.append("<ul>" if item else "</ul>")
            in_list = bool(item)
        tag = "li" if item else "p"
        blocks.append(f"<{tag}>{escape(line)}</{tag}>")
    if in_list:
        blocks.append("</ul>")
    return "\n        ".join(blocks) or "<p>See the full release on GitHub for details.</p>"


def render(release, source, site, changed):
    if not stable(release):
        raise ValueError("Expected a published, stable RaceItUp version")
    version = release["tag_name"]
    files = {a["name"] for a in release["assets"] if a["state"] == "uploaded" and a["size"] > 0}
    missing = (set(PACKAGES) | {"SHA256SUMS"}) - files
    if missing:
        raise ValueError(f"Incomplete release, keeping the existing site. Missing {sorted(missing)}")
    base = f"{REPO}/releases/download/{version}/"
    downloads = [f'<a class="action" href="{base}{name}">{os} <small>{kind}</small></a>'
                 for name, (os, kind) in PACKAGES.items()]

    assets = site / "assets"
    game = source / "game/assets"
    def copy_image(path, dest):
        if path.is_symlink() or not path.is_file() or not path.stat().st_size:
            raise ValueError(f"Invalid screenshot: {path}")
        shutil.copyfile(path, dest)
        return f"{quote(dest.relative_to(site).as_posix())}?v={version}"

    cameras = []
    views = ["Chase", "Cockpit", "Bonnet", "Bumper"]
    if (source / "game/assets/camera4.jpg").is_file():
        views.append("Far Chase")
    for i, name in enumerate(views):
        file = f"camera{i}.jpg"
        # The original 0.9.3 preview was captured with a transparent sky.
        # Use a daytime capture from the same build on the public site.
        preview = HERE / "far-chase.jpg" if version == "v0.9.3" and i == 4 else game / file
        # A release can provide new in-game captures after its packages are frozen.
        capture = HERE / version / file
        link = copy_image(capture if capture.is_file() else preview, assets / file)
        current = ' aria-current="true"' if not i else ''
        cameras.append(f'<a href="{link}"{current} data-alt="{name} view on Sunny Coast">{name}</a>')

    run = (source / "game/src/run.gd").read_text()
    labels = json.loads(re.search(r"const\s+MAPS\s*=\s*(\[[^\]]+\])", run)[1])
    maps = []
    for i, label in enumerate(labels):
        file = "ring.jpg" if label == "World Tour" and (game / "ring.jpg").is_file() else f"route{i}.jpg"
        if (game / file).is_file():
            link = copy_image(game / file, assets / file)
            maps.append(f'<div><img width="384" height="216" src="{link}" alt="">{escape(label)}</div>')
    if not maps:
        raise ValueError("No map images in the release")

    gallery = assets / "screenshots"
    if gallery.exists():
        shutil.rmtree(gallery)
    gallery.mkdir()
    captions = {
        "drive-menu": "Choose a drive",
        "computer-grid": "Meet your rivals",
        "four-car-arrival": "Four cars roll onto the Candy Circuit grid",
        "computer-race": "Leading the pack on Candy Circuit",
        "computer-results": "Finish order and time gaps",
        "home-095": "Creta II on the home screen",
        "about-095": "Where to find your version",
        "creta-ii-bodywork": "Creta II bodywork",
        "creta-ii-dashboard": "Creta II dashboard",
        "formula-cockpit": "Formula cockpit",
        "formula-wings": "Formula wings and mirrors",
        "gt-lighting": "GT headlights",
        "renault-scala-rear": "Renault Scala rear view",
        "collection": "All ten collectible cards",
        "race-trophy": "The trophy for a new personal best",
        "oncoming-toffee": "A Candy Circuit toffee across the centre line",
        "toffee": "Collect a toffee on Candy Circuit",
        "garage-identity": "Team name, windscreen text and logo",
        "respawn-shield": "Five seconds of protection after repair",
        "showroom": "The new RaceItUp home screen",
        "brand-about": "Logo and game version in Settings → About",
        "physics-contact": "Sparks and a glancing hit on Sunny Coast",
        "physics-wet-road": "Wet asphalt on the Pine Valley bridge",
        "contact": "Side scrape and health meter",
        "creta-map": "Live traffic and finish line",
        "creta-front": "Creta II headlights",
        "creta-rear": "Creta II roof spoiler and rear lights",
        "creta-garage": "Creta Signature horn",
        "scala-garage": "Renault Scala in the garage",
    }
    shots = []
    for filename in changed:
        path = source / filename
        link = copy_image(path, gallery / path.name)
        label = escape(captions.get(path.stem, re.sub(r"[-_]", " ", path.stem).title()))
        shots.append(f'<a href="{link}"><img loading="lazy" src="{link}" alt=""><span>{label}</span></a>')
    screenshots = '<div class="shots">' + "\n        ".join(shots) + '</div>' if shots else ""
    guide = ""
    if tuple(map(int, version[1:].split("."))) >= (0, 8, 5):
        guide = ('<p>Follow the blue arrow on the circuit map. Orange dots approach you, '
                 'cream dots travel your way and the chequered strip marks the finish.</p>'
                 '<p>Look below the distance for car health. Scrapes cost a few points. '
                 'At zero, your car repairs itself and returns with five seconds of protection.</p>')
    if tuple(map(int, version[1:].split("."))) >= (0, 8, 6):
        guide += ('<p>Try the same bend in the hatchback and the truck. '
                  'Brake a little earlier on wet roads and steer gently off the kerb. '
                  'Reduced motion softens body movement and keeps sparks steady.</p>')
    if tuple(map(int, version[1:].split("."))) >= (0, 8, 10):
        guide += ('<p>Each pickup earns 100 points. Watch for a new one every 100 metres. '
                  'Open the trophy on Home and choose <b>Collection</b> to see your ten cards.</p>')
    # Branding follows main even when the latest playable release predates it.
    brand = HERE.parents[1] / "branding"
    digest = hashlib.sha256()
    for src, dest in {
        "logos/raceitup-on-dark.svg": "wordmark.svg",
        "icons/raceitup.svg": "icon.svg",
        "icons/favicon.ico": "favicon.ico",
        "icons/icon-180.png": "apple-touch-icon.png",
        "social/share.png": "share.png",
    }.items():
        data = (brand / src).read_bytes()
        (assets / dest).write_bytes(data)
        digest.update(data)
    css = (brand / "tokens/colors.css").read_bytes() + (HERE / "style.css").read_bytes()
    racing = tuple(map(int, version[1:].split("."))) >= (0, 9, 6)
    rivals = "three" if (source / "game/src/grid_intro.gd").is_file() else "four"
    intro = (f"Race {rivals} computer drivers on eight maps, chase your best solo time "
             "or explore the landmarks of World Tour at your own pace." if racing else
             "Paint your car and race to the chequered flag on your favourite road. "
             "Explore landmarks in World Tour or drive as far as you like in Free Roam.")
    competition = (f"<p>Choose <b>Drive → Race Against Computer</b> to face {rivals} rivals. "
                   "Pick a map and difficulty, then press <b>Start Race</b>. "
                   "Watch the numbered cars on the map. First across the line wins. "
                   "Pick <b>Rematch</b> to try the same grid again.</p>" if racing else "")
    page = Template((HERE / "index.html").read_text()).substitute(
        intro=intro, solo="Solo Race" if racing else "Race", competition=competition,
        brand_hash=digest.hexdigest()[:10], version=version, repo=REPO, driving_guide=guide, notes=notes(release.get("body")), screenshots=screenshots,
        css_hash=hashlib.sha256(css).hexdigest()[:10], checksums=base+"SHA256SUMS",
        cameras="\n          ".join(cameras), maps="\n        ".join(maps),
        downloads="\n          ".join(downloads))
    (site / "index.html").write_text("\n".join(line.rstrip() for line in page.splitlines())+"\n")
    (site / "style.css").write_bytes(css)
    (site / "release.js").unlink(missing_ok=True)
    print(f"{version}: {len(downloads)} installers, {len(cameras)} views, {len(maps)} maps, {len(shots)} new screenshots")


if __name__ == "__main__":
    metadata, source, site = map(Path, sys.argv[1:])
    release = json.loads(metadata.read_text())
    render(release, source, site, changed_images(release))
