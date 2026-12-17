"""Offline checks for the packaged standard openings and archival visual fixtures."""

import hashlib
import itertools
import json
from pathlib import Path
import unittest

from check_flutter_release import check as check_release


ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "clients/aonw_flutter/assets"
SCENARIOS = {
    "aonw2_starter": ("aonw2_local_duel", 2),
    "dravonia": ("dravonia_local", 4),
    "myranth": ("myranth_local", 3),
    "terenos": ("terenos_local", 3),
    "verdantia": ("verdantia_local", 4),
}


def position(item):
    return item["col"], item["row"]


def distance(left, right):
    """Odd-q coordinates from the authored map files."""
    x = left[0] - right[0]
    z = (left[1] - left[0] // 2) - (right[1] - right[0] // 2)
    return max(abs(x), abs(z), abs(x + z))


class PackagedOpeningTest(unittest.TestCase):
    def test_authored_starts(self):
        for map_id, (scenario_id, seats) in SCENARIOS.items():
            with self.subTest(map_id=map_id):
                source = ROOT / f"content/maps/{map_id}/map.json"
                packed = ASSETS / f"maps/{map_id}/map.json"
                self.assertEqual(source.read_bytes(), packed.read_bytes())
                world = json.loads(packed.read_bytes())
                self.assertEqual(world["gridLayout"], "oddQFlatTop")
                self.assertEqual(world["mapName"], map_id)
                scenario = json.loads((ASSETS / f"scenarios/{scenario_id}.json").read_bytes())
                self.assertEqual(scenario["scenarioId"], scenario_id)
                self.assertEqual(scenario["mapId"], map_id)
                self.assertEqual(scenario["rulesetId"], "aonw-standard")
                units = scenario["initialUnits"]
                self.assertEqual(sum(u["kind"] == "settler" for u in units), seats)
                self.assertEqual(len(units), 2 * seats)
                self.assertEqual(len({position(u) for u in units}), len(units))
                self.assertEqual(scenario["schemaVersion"], 2)
                self.assertTrue(0 < scenario["startSeed"] <= 2147483647)
                goals = {position(g["hex"]) for g in world["objectives"]}
                # A stricter authoring convention than movement in the game.
                land = {position(t) for t in world["tiles"]
                        if {"mountain", "ocean", "lake"}.isdisjoint(t["terrainTags"])}
                centers = []
                for number in range(1, seats + 1):
                    owner = f"player-{number}"
                    pair = {u["kind"]: u for u in units if u["ownerPlayerId"] == owner}
                    self.assertEqual(set(pair), {"warrior", "settler"})
                    for kind, unit in pair.items():
                        self.assertEqual(unit["id"], f"{owner}-{kind}")
                        self.assertIn(position(unit), land - goals)
                    center = position(pair["settler"])
                    self.assertEqual(distance(center, position(pair["warrior"])), 1)
                    self.assertGreaterEqual(sum(distance(center, p) == 1 for p in land - goals), 2)
                    centers.append(center)
                for a, b in itertools.combinations(centers, 2):
                    self.assertGreaterEqual(distance(a, b), 3)

    def test_release_configuration(self):
        check_release("https://api.aonw.net", "1")
        check_release("https://example.org:8443/", "23")
        for url in ("http://127.0.0.1:8080", "https://localhost", "https://[::1]",
                    "https://user@example.org", "https://example.org/path", "not-an-origin"):
            with self.subTest(origin=url), self.assertRaises(ValueError):
                check_release(url, "1")
        for number in ("", "0", "-1", "1.5"):
            with self.subTest(build=number), self.assertRaises(ValueError):
                check_release("https://api.aonw.net", number)

    def test_reference_images(self):
        count = 0
        for group in ("menu", "setup", "map", "hud", "production"):
            path = ROOT / f"docs/parity/reference-{group}"
            manifest = json.loads((path / "manifest.json").read_bytes())
            revision = next(manifest[key] for key in ("sourceRevision", "referenceRevision", "revision")
                            if key in manifest)
            self.assertEqual(revision, "c6473641e57eb4337218234669c361db01c45d6e")
            images = manifest["images"]
            if isinstance(images, list):
                images = {item["file"]: item["sha256"] for item in images}
            self.assertEqual(set(images), {image.name for image in path.glob("*.png")})
            for name, digest in images.items():
                with self.subTest(group=group, image=name):
                    self.assertEqual(hashlib.sha256((path / name).read_bytes()).hexdigest(), digest)
                    count += 1
        self.assertEqual(count, 84)


if __name__ == "__main__":
    unittest.main()
