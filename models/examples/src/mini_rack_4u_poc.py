"""Experimental 4U mini-rack parts; not a load-rated or verified assembly.

Run: python models/examples/src/mini_rack_4u_poc.py
Requires CadQuery. Outputs are placed in the repository's exports directory.
"""

import argparse
from pathlib import Path

import cadquery as cq

from m5_insert_test_swatch import swatch


OUTER_WIDTH = 254.0
DEPTH = 200.0
U_HEIGHT = 44.45
U_COUNT = 4
HEIGHT = U_COUNT * U_HEIGHT
PROFILE = 18.0
WALL = 3.2
CORNER_SIZE = 26.0
INSERT_DIAMETER = 6.4
INSERT_DEPTH = 12.0
BOSS_DIAMETER = 12.2
LEAD_IN = 0.5
CLEARANCE = 5.4
COUNTERBORE = 9.5
COUNTERBORE_DEPTH = 5.2


def block(x, y, z, dx, dy, dz):
    return cq.Workplane("XY").box(dx, dy, dz, centered=(False, False, False)).translate((x, y, z))


def cylinder(radius, length, origin, direction):
    return cq.Solid.makeCylinder(radius, length, cq.Vector(*origin), cq.Vector(*direction))


def cone(r1, r2, length, origin, direction):
    return cq.Solid.makeCone(r1, r2, length, cq.Vector(*origin), cq.Vector(*direction))


def rack_rail():
    # X is the rail length; the mounting face is the bed-facing Z=0 face.
    rail = block(0, 0, 0, HEIGHT, PROFILE, WALL).union(
        block(0, 0, 0, HEIGHT, WALL, PROFILE)
    )
    rail = rail.edges("|X").chamfer(1.5)
    center_y = (OUTER_WIDTH - 236.5) / 2
    for u in range(U_COUNT):
        for offset in (6.35, 22.225, 38.1):
            x = u * U_HEIGHT + offset
            rail = rail.union(cylinder(BOSS_DIAMETER / 2, 8.0, (x, center_y, WALL), (0, 0, 1)))
            rail = rail.cut(cylinder(INSERT_DIAMETER / 2, 12.0, (x, center_y, -0.1), (0, 0, 1)))
            rail = rail.cut(
                cone(INSERT_DIAMETER / 2 + LEAD_IN, INSERT_DIAMETER / 2,
                     LEAD_IN, (x, center_y, 0), (0, 0, 1))
            )
    for u in range(1, U_COUNT):
        x = u * U_HEIGHT
        gusset = (
            cq.Workplane("YZ", origin=(x - WALL / 2, 0, 0))
            .polyline([(WALL, WALL), (12, WALL), (WALL, 12)])
            .close().extrude(WALL)
        )
        rail = rail.union(gusset)
    return rail


def corner_bracket():
    # Three outside faces and their reinforced screw seats. Offset axes avoid
    # intersecting fasteners; this is a fit-study, not a finished corner joint.
    size = CORNER_SIZE
    part = block(0, 0, 0, WALL, size, size)
    part = part.union(block(0, 0, 0, size, WALL, size))
    part = part.union(block(0, 0, 0, size, size, WALL))
    gusset = (cq.Workplane("YZ")
              .polyline([(WALL, WALL), (WALL + 5, WALL), (WALL, WALL + 5)])
              .close().extrude(size))
    for angle in (0, 120, 240):
        part = part.union(gusset.rotate((0, 0, 0), (1, 1, 1), angle))
    seats = (
        ((0, 8, 8), (1, 0, 0)),
        ((18, 0, 15), (0, 1, 0)),
        ((8, 18, 0), (0, 0, 1)),
    )
    for origin, direction in seats:
        part = part.union(cylinder(BOSS_DIAMETER / 2, 8.4, origin, direction))
    for origin, direction in seats:
        part = part.cut(cylinder(CLEARANCE / 2, 8.5, origin, direction))
        part = part.cut(cylinder(COUNTERBORE / 2, COUNTERBORE_DEPTH, origin, direction))
    return part


def brace(length):
    # Open channel with raised end rings and axial insert pockets.
    part = block(0, 0, 0, length, PROFILE, WALL)
    part = part.union(block(0, 0, WALL, length, WALL, WALL))
    part = part.union(block(0, PROFILE - WALL, WALL, length, WALL, WALL))
    for x in (0, length - 14):
        part = part.union(cylinder(BOSS_DIAMETER / 2, 14, (x, PROFILE / 2, PROFILE / 2), (1, 0, 0)))
        part = part.union(block(x, 0, WALL, WALL, WALL, PROFILE - WALL))
        part = part.union(block(x, PROFILE - WALL, WALL, WALL, WALL, PROFILE - WALL))
        part = part.union(block(x, 0, PROFILE - WALL, WALL, PROFILE, WALL))
    for x, direction in ((0, 1), (length, -1)):
        part = part.cut(cylinder(INSERT_DIAMETER / 2, INSERT_DEPTH, (x, PROFILE / 2, PROFILE / 2), (direction, 0, 0)))
        part = part.cut(cone(INSERT_DIAMETER / 2 + LEAD_IN, INSERT_DIAMETER / 2,
                             LEAD_IN, (x, PROFILE / 2, PROFILE / 2), (direction, 0, 0)))
    free_length = length - 36
    slots = max(1, int(free_length // 35))
    for i in range(slots):
        x = 18 + free_length * (i + 0.5) / slots
        slot = (cq.Workplane("XY").center(x, PROFILE / 2)
                .slot2D(min(24.0, free_length / slots - 5), 5.0, 0).extrude(WALL))
        part = part.cut(slot)
    return part


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parents[3] / "exports")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    parts = {
        "rack_rail_4u": (rack_rail(), 4),
        "corner_bracket": (corner_bracket(), 8),
        "width_brace": (brace(OUTER_WIDTH - 2 * CORNER_SIZE), 4),
        "depth_brace": (brace(DEPTH - 2 * CORNER_SIZE), 4),
        "m5_insert_test_swatch": (swatch(), 0),
    }
    volume = 0.0
    for name, (part, count) in parts.items():
        shape = part.val()
        if not shape.isValid() or len(shape.Solids()) != 1:
            raise ValueError(f"{name} must be a single valid solid")
        volume += shape.Volume() * count
        print(f"{name}: {shape.Volume() / 1000:.2f} cm³ each; quantity {count}")
        for extension in ("step", "stl"):
            path = args.output / f"{name}.{extension}"
            cq.exporters.export(part, str(path), tolerance=0.05, angularTolerance=0.1)
            print(f"  {path}")
    print(f"Frame solid volume: {volume / 1000:.2f} cm³")
    print(f"Solid PETG mass at 1.27 g/cm³: {volume / 1000 * 1.27:.1f} g")
    print("Prototype only: joint fit, printability, and load capacity are not validated.")


if __name__ == "__main__":
    main()
