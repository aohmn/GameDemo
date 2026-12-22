"""Self-test: runs every PixelArtStudio tool on the bundled examples and on bad input.

Usage: python scripts/selftest.py        (prints "SELFTEST OK n/n", exit 0; else exit 1)
Outputs go to a temporary folder that is removed afterwards; nothing is written into the skill folder.
"""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
EX = HERE.parent / "assets" / "examples"
results = []


def run(script, *args, expect=0):
    """Run a script with DeprecationWarning promoted to an error; return (ok, last output line)."""
    cmd = [sys.executable, "-W", "error::DeprecationWarning", str(HERE / script), *map(str, args)]
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=240)
    out = (p.stdout.strip() or p.stderr.strip()).splitlines()
    last = out[-1][:140] if out else ""
    ok = (p.returncode == 0) if expect == 0 else (p.returncode != 0 and not p.stderr.count("Traceback"))
    return ok, (last if ok else f"rc={p.returncode} {p.stderr.strip()[-300:] or last}")


def check(name, ok, detail=""):
    results.append(ok)
    print(("OK   " if ok else "FAIL ") + f"{name}: {detail}")


def group(name, jobs, tmp, script, extra=()):
    bad = []
    for i, src in enumerate(jobs):
        out = tmp / f"{script}-{i}"
        args = [src, "--out", out, *extra]
        ok, detail = run(script, *args) if script != "pixel_art.py" else run(script, "render", *args)
        has_png = any(out.glob("**/*.png")) if ok else False
        if not (ok and has_png):
            bad.append(f"{Path(src).relative_to(EX)} -> {detail}")
    check(name, not bad, f"{len(jobs)} file" if not bad else "; ".join(bad))


def main():
    with tempfile.TemporaryDirectory(prefix="pixelart-selftest-") as t:
        tmp = Path(t)
        sprites = [EX / "beacon/source.json", EX / "potion-variants/source.json", EX / "ui-components/source.json"]
        sprites += sorted((EX / "rpg-kit").glob("*.json"))
        sprites += [EX / "side-scroller" / f"{n}.json" for n in ("hero", "big", "props", "tiles", "items")]
        group("render hand-drawn grids", sprites, tmp, "pixel_art.py")
        group("character generator (4 + 8 directions)", sorted((EX / "characters").glob("*/recipe.json")), tmp, "character.py")
        r8 = tmp / "recipe8.json"
        recipe = json.loads((EX / "characters/ranger/recipe.json").read_text(encoding="utf-8"))
        recipe["directions"] = 8
        r8.write_text(json.dumps(recipe), encoding="utf-8")
        ok, d = run("character.py", r8, "--out", tmp / "c8")
        check("character 8 directions", ok and '"frames": 32' in d, d)
        group("ui kits", [EX / "interface-kit/recipe.json", EX / "side-scroller/hud.json"], tmp, "ui.py")
        group("tilemap scenes", [EX / "side-scroller/scene.json", EX / "side-scroller/battle.json"], tmp, "tilemap.py")
        group("world generator", [EX / "world-workshop/recipe.json"], tmp, "world.py")
        group("image editing", [EX / "image-editing/recipe.json"], tmp, "image_ops.py")
        group("layered animation", [EX / "layered-animation/recipe.json", EX / "skill-cast/recipe.json"], tmp, "animate.py")
        ok, d = run("pixel_art.py", "from-png", EX / "beacon/atlas.png", tmp / "fp.json")
        check("from-png", ok and (tmp / "fp.json").exists(), d)
        ok, d = run("pixel_art.py", "inspect", EX / "beacon/atlas.png")
        check("inspect", ok, d)

        # Large canvas (128x128) renders; bad input fails cleanly with a message, no traceback.
        w = 128
        row = "." * 32 + "a" * 32 + "b" * 32 + "." * 32
        big = {"version": 1, "name": "big", "canvas": [w, w], "pivot": [64, w], "palette": {"a": "#334455", "b": "#ddaa77"},
               "frames": [{"name": "f0", "duration_ms": 100, "rows": [row] * w}]}
        (tmp / "big.json").write_text(json.dumps(big), encoding="utf-8")
        ok, d = run("pixel_art.py", "render", tmp / "big.json", "--out", tmp / "big")
        check("render 128x128", ok, d)
        bad_cases = {
            "short row": dict(big, canvas=[16, 16], pivot=[8, 16], frames=[{"name": "f", "duration_ms": 1, "rows": ["abc"] * 16}]),
            "unknown palette key": dict(big, canvas=[2, 2], pivot=[1, 2], frames=[{"name": "f", "duration_ms": 1, "rows": ["zz", "zz"]}]),
        }
        for label, doc in bad_cases.items():
            p = tmp / f"{label.replace(' ', '_')}.json"
            p.write_text(json.dumps(doc), encoding="utf-8")
            ok, d = run("pixel_art.py", "render", p, "--out", tmp / "bad", expect=1)
            check(f"rejects {label}", ok, "clean error")
        (tmp / "broken.json").write_text('{"version":1,', encoding="utf-8")
        ok, d = run("pixel_art.py", "render", tmp / "broken.json", "--out", tmp / "bad", expect=1)
        check("rejects broken JSON", ok, "clean error")

    passed = sum(results)
    print(f"SELFTEST {'OK' if passed == len(results) else 'FAILED'} {passed}/{len(results)}")
    sys.exit(0 if passed == len(results) else 1)


if __name__ == "__main__":
    main()
