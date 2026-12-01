"""Deterministic tests for direct wall-edge chunk generation."""

import json
import tempfile
import unittest
from pathlib import Path

from tools.pipeline import generate_chunks


class WallEdgePipelineTests(unittest.TestCase):
    def test_rectangle_perimeter_is_single_canonical_boundary(self):
        footprint = {(x, y) for x in range(6) for y in range(5)}
        self.assertEqual(len(generate_chunks.boundary_cells(footprint)), 18)
        edges = generate_chunks.perimeter_edges(footprint)
        self.assertEqual(len(edges), 22)
        self.assertEqual(sum(side == "N" for _, _, side in edges), 12)
        self.assertEqual(sum(side == "W" for _, _, side in edges), 10)
        self.assertEqual(len(edges), len(set(edges)))

    def test_chunk_coordinates_handle_negative_world_cells(self):
        chunks = {}
        generate_chunks.add_chunk_edge(chunks, -1, -1, "N")
        self.assertEqual(chunks, {(-1, -1): {"31,31": ["N"]}})

    def test_demo_writes_direct_edges_and_keeps_door_gap(self):
        with tempfile.TemporaryDirectory() as temp_dir:
            output = Path(temp_dir)
            generate_chunks.generate_demo_chunks(output)
            chunk_files = sorted(output.glob("chunk_*.json"))
            self.assertEqual(len(chunk_files), 9)
            all_edges = set()
            for path in chunk_files:
                payload = json.loads(path.read_text(encoding="utf-8"))
                self.assertIn("wall_edges", payload)
                cx, cy = payload["chunk"]
                for local_key, sides in payload["wall_edges"].items():
                    lx, ly = (int(value) for value in local_key.split(","))
                    for side in sides:
                        edge = (cx * 32 + lx, cy * 32 + ly, side)
                        self.assertNotIn(edge, all_edges)
                        all_edges.add(edge)
            self.assertEqual(len(all_edges), 25)
            self.assertNotIn((7, 10, "N"), all_edges)
            self.assertEqual(json.loads((output / "manifest.json").read_text())[
                "chunks_radius"
            ], 1)


if __name__ == "__main__":
    unittest.main()
