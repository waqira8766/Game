# The Forgotten Oath — city art

## Materials

Local Poly Haven inventory, used under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). The following sources were rescaled, tone balanced, combined or recoloured for the city:

- Charlotte Baglioni — [Old Stone Wall 02](https://polyhaven.com/a/old_stone_wall_02): `ashlar.jpg`, `ashlar_n.jpg`.
- Rob Tuytel — [Cobblestone Floor 04](https://polyhaven.com/a/cobblestone_floor_04): `street.jpg`, `street_n.jpg`.
- Rob Tuytel — [Plastered Wall 03](https://polyhaven.com/a/plastered_wall_03): `lime.jpg`, weathering on the masonry, street and mosaic, and surface grain for the original staggered terrace paving (`terrace.jpg`, `terrace_n.jpg`). The paving also supplies the wave breakup in `tide.gdshader`.
- Amal Kumar — [Clay Roof Tiles 02](https://polyhaven.com/a/clay_roof_tiles_02): `coppi.jpg`.

## Garden

`olive.png` and `cypress.png` are original crossed-card atlases derived from local RootCause v0.1.0 tree generation. Source commands: `rootcause generate olive --seed 27` and `rootcause generate hinoki_cypress --seed 109`. Orthogonal projections of the generated wood triangles and leaf positions were painted with clustered foliage. Only the baked textures are needed at runtime.

## Architecture

Original in-engine geometry, layout, eight-point mosaic pattern and sea shader. `city.gd` combines these materials with indexed building, garden, waterfront and distant landmark batches. No external service or asset download is used at runtime.
