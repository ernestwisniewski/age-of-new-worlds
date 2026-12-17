"""Compare the five shipped maps with the pinned, read-only aonw archive."""

import hashlib
import json
import math
import os
from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = Path(os.environ.get("AONW_REFERENCE_REPO", ROOT.parent / "aonw"))
REVISION = "c6473641e57eb4337218234669c361db01c45d6e"
MAPS = ("aonw2_starter", "dravonia", "myranth", "terenos", "verdantia")
MANIFEST = "map_texture_manifest.json"


def archived(path):
    return subprocess.check_output(
        ["git", "-C", str(ARCHIVE), "show", f"{REVISION}:{path}"]
    )


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify_document(name, package):
    path = f"content/maps/{name}/map.json"
    old = json.loads(archived(path))
    # These three fields are now derived by Rust. Print the independent
    # fingerprint checked against inspectMap in native_reference_maps_test.dart.
    fields = []
    for tile in sorted(old["tiles"], key=lambda t: (t["col"], t["row"])):
        fields.append([tile["col"], tile["row"], tile.pop("displayTerrain"),
                       tile.pop("yieldTerrain"), sorted(tile.pop("terrains"))])
    digest = hashlib.sha256(json.dumps(fields, separators=(",", ":")).encode()).hexdigest()
    data = (ROOT / path).read_bytes()
    require(json.loads(data) == old, f"{name}: map data differ from archive")
    require((package / "map.json").read_bytes() == data, f"{name}: stale client map")
    print(f"{name}: {len(fields)} hexes, objectives={len(old['objectives'])}, "
          f"derived terrain SHA-256 {digest}")
    return old


def verify_textures(name, package, world):
    bundle = json.loads((package / MANIFEST).read_bytes())
    for key in ("cols", "rows", "gridLayout"):
        require(bundle[key] == world[key], f"{name}: manifest {key} mismatch")
    require(bundle["mapId"] == name, f"{name}: wrong map ID")
    # Odd columns extend half a hex below even columns, including on Myranth
    # where the last column itself is even.
    width = 120 + 90 * (world["cols"] - 1)
    height = 60 * math.sqrt(3) * (world["rows"] + 0.5)
    for key, expected in (("worldWidth", width), ("worldHeight", height)):
        require(math.isclose(bundle[key], expected), f"{name}: incorrect {key}")

    pages = bundle["pages"]
    for index, page in enumerate(pages):
        file = f"page_{index:02}.jpg"
        require(page["file"] == file, f"{name}: unexpected page {index}")
        digest = hashlib.sha256((package / file).read_bytes()).hexdigest()
        require(page["sha256"] == digest, f"{name}: changed {file}")

    if name == "aonw2_starter":
        # The archive has a map document for the Godot prototype, no JPEG.
        print("  Starter uses a generated texture (no archived image).")
        return

    prefix = f"assets/runtime/maps/{name}"
    old = json.loads(archived(f"{prefix}/{MANIFEST}"))
    for key in ("mapId", "cols", "rows", "worldWidth", "filterQuality",
                "pageSizeLimit", "gutter", "averageColors"):
        require(old[key] == bundle[key], f"{name}: {key} differs from archive")
    require(len(pages) == len(old["pages"]), f"{name}: page count mismatch")
    if name == "myranth":
        require(math.isclose(old["worldHeight"] + 30 * math.sqrt(3), height),
                "Myranth: archival height mismatch")
        # Approved resampling for the corrected board. Detect a different
        # raster even when someone regenerates the embedded page hashes.
        hashes = "".join(page["sha256"] for page in pages).encode()
        require(hashlib.sha256(hashes).hexdigest() ==
                "293fb7d2667422907188a84b4d3079defa10141129dd0c61b69e8e1f7e4707be",
                "Myranth: repacked texture has changed, compare with archive")
        print("  Myranth: six repacked pages, original per-hex color samples, "
              "corrected odd-column extent.")
        return

    for key in ("worldHeight", "compiledScale"):
        require(old[key] == bundle[key], f"{name}: {key} differs from archive")
    for before, page in zip(old["pages"], pages):
        require(all(page[k] == v for k, v in before.items()),
                f"{name}: placement changed for {page['file']}")
        digest = hashlib.sha256(archived(before["asset"])).hexdigest()
        require(page["sha256"] == digest, f"{name}: different {page['file']}")
    print(f"  {len(pages)} identical JPEG pages and destinations.")


if __name__ == "__main__":
    try:
        for map_id in MAPS:
            directory = ROOT / "clients/aonw_flutter/assets/maps" / map_id
            verify_textures(map_id, directory, verify_document(map_id, directory))
    except (OSError, KeyError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(f"Reference map check failed: {error}")
