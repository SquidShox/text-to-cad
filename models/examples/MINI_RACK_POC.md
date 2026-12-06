# 4U mini-rack fit study

This is a **proof of concept, not an assembled or load-rated rack**. The parts
are separate geometry studies: the rail has no end fasteners or alignment
keys, and the corner screw seats do not establish a mating joint with the rail
and braces. The overlapping 177.8 mm overall height and 254 mm assembled width
have not been demonstrated. Do not mount equipment or apply loads to these
parts; redesign and physically test the joints first. No 15 kg rating or 2×
safety factor has been established.

The study uses 18 mm rails, 4U hole spacing and nominal 236.5 mm horizontal
mounting pitch. A 254 mm outside width with full-width rails implies a 218 mm
clear opening. Braces are 202 mm and 148 mm long, respectively, assuming
26 mm corners at each end. The corners are hollow three-face brackets rather
than solid cubes. Rail lengthwise edges are chamfered; the other requested
external edge chamfers and rail keys are not modeled.

The frame's calculated solid volume is approximately 275.3 cm³, or 350 g at
1.27 g/cm³, excluding the swatch and print waste. Actual slicer usage depends
on settings. Print orientation, unsupported overhangs, insertion fit, pull-out
strength, and swatch print time remain unverified. In particular, horizontal
brace holes and corner counterbores may need supports or bridging.

## Generate the files

With Python and CadQuery installed, run from the repository root:

```sh
python models/examples/src/mini_rack_4u_poc.py
```

The script writes STEP and STL files for the rail, corner, two braces and M5
insert test swatch to `exports/`. It imports the companion
`models/examples/src/m5_insert_test_swatch.py`. Use `--output <directory>` to
choose another destination. The swatch is for checking fit only, not joint
strength. Geometry and print tolerances must be validated on the actual printer
and with the actual inserts.
