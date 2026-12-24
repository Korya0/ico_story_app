#!/usr/bin/env python3
"""Build an interactive app preview into a central preview repo.
Run from anywhere:
    python build.py <project_dir> [--skip-flutter] [--out <publish_dir>] [--push]

Needs: flutter on PATH, and `pip install segno` for the QR code.
Output: <publish_dir>/<slug>/{index.html,app/} + <publish_dir>/index.html (gallery).
publish_dir order: --out, APP_PREVIEW_PUBLISH_DIR env, config["publishDir"], ../app-previews.
"""
import base64, json, mimetypes, os, re, shutil, subprocess, sys
from pathlib import Path

SKILL = Path(__file__).resolve().parent.parent
SECRETS = {
    "Stripe secret key": r"sk_(live|test)_[0-9a-zA-Z]{16,}",
    "Private key": r"-----BEGIN [A-Z ]*PRIVATE KEY-----",
    "Google API key": r"AIza[0-9A-Za-z_\-]{35}",
    "AWS access key": r"AKIA[0-9A-Z]{16}",
    "GitHub token": r"gh[pousr]_[0-9A-Za-z]{36}",
}


def data_uri(path: Path) -> str:
    mime = mimetypes.guess_type(path.name)[0] or "image/png"
    return f"data:{mime};base64,{base64.b64encode(path.read_bytes()).decode()}"


def publish_dir(project: Path, config: dict, out_arg: str | None) -> Path:
    raw = (out_arg or os.environ.get("APP_PREVIEW_PUBLISH_DIR")
           or config.get("publishDir") or "../app-previews")
    path = Path(raw).expanduser()
    if not path.is_absolute():
        path = (project / path).resolve()
    return path


def write_gallery(root: Path) -> None:
    cards = []
    for meta in sorted(root.glob("*/preview-meta.json")):
        try:
            data = json.loads(meta.read_text(encoding="utf-8"))
        except (ValueError, OSError):
            continue
        icon = meta.parent / "icon.png"
        fallback = meta.parent / "app" / "icons" / "Icon-192.png"
        if icon.exists():
            icon_path = f"./{meta.parent.name}/icon.png"
        elif fallback.exists():
            icon_path = f"./{meta.parent.name}/app/icons/Icon-192.png"
        else:
            icon_path = ""
        cards.append({
            "slug": meta.parent.name,
            "name": data.get("name", meta.parent.name),
            "tagline": data.get("tagline", ""),
            "icon": icon_path,
        })
    items = "[" + ",\n".join(json.dumps(c, ensure_ascii=False).replace("<", "\\u003c") for c in cards) + "]"
    shell = (SKILL / "template" / "gallery.html").read_text(encoding="utf-8")
    (root / "index.html").write_text(shell.replace("__CARDS__", items), encoding="utf-8")
    (root / ".nojekyll").write_text("", encoding="utf-8")


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    project = Path(sys.argv[1]).resolve()
    config = json.loads((project / "app-preview.json").read_text(encoding="utf-8"))
    if config.get("confidential"):
        sys.exit("Stopped: this project is marked confidential and must not be published.")

    slug = config.get("slug") or re.sub(
        r"[^a-z0-9-]+", "-", str(config.get("name", project.name)).lower()
    ).strip("-") or "app"
    publish = publish_dir(project, config, None)

    if "--out" in sys.argv:
        idx = sys.argv.index("--out")
        if idx + 1 >= len(sys.argv):
            sys.exit("--out needs a directory")
        publish = publish_dir(project, config, sys.argv[idx + 1])

    if "--skip-flutter" not in sys.argv:
        flutter = shutil.which("flutter")
        if not flutter:
            sys.exit("flutter not found on PATH")
        subprocess.run([flutter, "build", "web", "--release", "-t", "lib/main_demo.dart"],
                       cwd=project, check=True)

    web = project / "build" / "web"
    if not (web / "index.html").exists():
        sys.exit("build/web/index.html is missing")

    found = []
    for file in web.rglob("*"):
        if file.is_file() and file.suffix in {".js", ".json", ".html", ".env", ".txt", ".yaml"}:
            text = file.read_text(encoding="utf-8", errors="ignore")
            found += [f"{name} in {file.relative_to(web)}" for name, rx in SECRETS.items() if re.search(rx, text)]
    if found:
        sys.exit("Stopped, possible secrets in the build:\n  " + "\n  ".join(sorted(set(found))))

    out = publish / slug
    shutil.rmtree(out / "app", ignore_errors=True)
    shutil.copytree(web, out / "app")

    index = out / "app" / "index.html"
    # relative base so the folder works on any host and sub-path
    index.write_text(re.sub(r'<base href="[^"]*"\s*/?>', '<base href="./">',
                            index.read_text(encoding="utf-8")), encoding="utf-8")

    for holder, key, target in ((config, "icon", "iconData"),
                                (config.get("nativeSplash") or {}, "image", "imageData")):
        if holder.get(key):
            image = project / holder[key]
            if image.exists():
                holder[target] = data_uri(image)
            else:
                print(f"warning: {holder[key]} not found")
            del holder[key]

    url = config.get("previewUrl", "")
    if url.startswith("https://") and "USER" not in url:
        try:
            import io
            import segno
            buffer = io.BytesIO()
            segno.make(url, error="m", micro=False).save(
                buffer, kind="svg", border=4, dark="#000", light="#fff", xmldecl=False, omitsize=True, nl=False)
            config["qrSvg"] = buffer.getvalue().decode()
        except ImportError:
            print("warning: no QR code, run: pip install segno")

    # "<" escaped so config text can never close the script tag
    payload = json.dumps(config, ensure_ascii=False).replace("<", "\\u003c")
    shell = (SKILL / "template" / "shell.html").read_text(encoding="utf-8")
    (out / "index.html").write_text(shell.replace("__CONFIG__", payload), encoding="utf-8")
    (out / "preview-meta.json").write_text(json.dumps({
        "slug": slug,
        "name": config.get("name", slug),
        "tagline": config.get("tagline", ""),
    }, ensure_ascii=False), encoding="utf-8")
    write_gallery(publish)
    print(f"Built {out}\nGallery: {publish}/index.html")
    print(f'Test:  python -m http.server 8080 -d "{publish}"   then open http://localhost:8080/{slug}/')

    if "--push" in sys.argv:
        if not (publish / ".git").exists():
            sys.exit(f"{publish} is not a git repo; cannot push")
        subprocess.run(["git", "add", "-A"], cwd=publish, check=True)
        if subprocess.run(["git", "diff", "--cached", "--quiet"], cwd=publish).returncode:
            subprocess.run(["git", "commit", "-m", f"preview: update {slug}"], cwd=publish, check=True)
        subprocess.run(["git", "push", "origin", "HEAD"], cwd=publish, check=True)


if __name__ == "__main__":
    main()
