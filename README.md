# A Parametric Deep Groove Ball Bearing

I wanted to create arbitrary bearings to integrate with other parts.

![parametric deep groove bearings](./images/parametric_deep_groove_bearings.jpg)

Pictured: Some bearings generated using this

- A "633" (4 mm inside diameter, 13 mm outside diameter, 4mm thick) bearing using 3 mm balls.
- A "6002" bearing (clear) using 4 mm balls.
- A 180 mm i.d. , 200 mm o.d., 10 mm thick bearing using 6 mm balls.

The small size limit seems to be 3mm steel balls, based on the feature and quality of tolerances for 3D printing.
Although this is also because I have only tried 3mm balls. At some point I would like to try 2 mm balls.

So far I have only 6 mm balls as the large size as well.

## Strategy

The OpenSCAD model was the first attempt. Where we carve a donut and then pocket out the raceway.

The FreeCAD model has evolved to use a single master sketch and revolve the inner and outer races about the Z axis.

Both use a 'gothic arch' approach for the ball track groove.

## Printing

I have tried PETG, PETG-CF. 2 mm layer height. No supports.

I first adjusted the xy-scaling in the slicer but I was not happy with this requirement,
as depending on the material and even the size of the bearing we had to fight to get dimensional accuracy.

The FreeCad model now supports adjustment

## Reference

- 1: <https://www.thingiverse.com/thing:6974069>

  This is the source project that was used to base this project on.

  In their description they link to another place they used as their inspiration.

- 2: <https://www.printables.com/model/1343617-parametric-deep-groove-ball-bearing/files>

  This is the cool design in onshape they refer to.
