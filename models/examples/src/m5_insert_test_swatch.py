"""M5 heat-set insert fit swatch. Run with Python and CadQuery installed.

The swatch checks pilot fit, not the strength of a rack joint. Print time,
dimensional accuracy and insert retention depend on the printer and insert.
"""

from pathlib import Path
import argparse

import cadquery as cq


LENGTH = 45.0
WIDTH = 18.0
HEIGHT = 14.0
BOSS_DIAMETER = 12.2
BOSS_HEIGHT = 2.0
POCKET_DEPTH = 12.0
CHAMFER = 0.5
PILOTS = (6.2, 6.3, 6.4)
CENTERS = (-15.0, 0.0, 15.0)


def swatch():
    base_height = HEIGHT - BOSS_HEIGHT
    part = cq.Workplane("XY").box(LENGTH, WIDTH, base_height, centered=(True, True, False))
    for x, diameter in zip(CENTERS, PILOTS):
        boss = cq.Solid.makeCylinder(
            BOSS_DIAMETER / 2, BOSS_HEIGHT, cq.Vector(x, 0, base_height)
        )
        part = part.union(boss)

        bore = cq.Solid.makeCylinder(
            diameter / 2, POCKET_DEPTH, cq.Vector(x, 0, HEIGHT - POCKET_DEPTH)
        )
        lead_in = cq.Solid.makeCone(
            diameter / 2,
            diameter / 2 + CHAMFER,
            CHAMFER,
            cq.Vector(x, 0, HEIGHT - CHAMFER),
        )
        part = part.cut(bore).cut(lead_in)

        label = (
            cq.Workplane("XY")
            .workplane(offset=base_height)
            .center(x, -7.4)
            .text(f"{diameter:.1f}", 2.0, 0.4, combine=True)
        )
        part = part.union(label)
    return part


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output",
        type=Path,
        default=Path(__file__).resolve().parents[3] / "exports",
        help="output directory (default: repository exports/)",
    )
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    part = swatch()
    for extension in ("step", "stl"):
        path = args.output / f"m5_insert_test_swatch.{extension}"
        cq.exporters.export(part, str(path))
        print(path)


if __name__ == "__main__":
    main()
