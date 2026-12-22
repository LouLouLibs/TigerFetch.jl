# A map of Minnesota

This example downloads three layers for Minnesota (counties, primary and
secondary roads, and area hydrography) and draws them with
[GeoMakie](https://github.com/MakieOrg/GeoMakie.jl). Besides `TigerFetch`, it
uses CairoMakie, GeoMakie, GeometryOps, DataFrames, DataFramesMeta, Shapefile
and ZipFile; loading ZipFile lets Shapefile read the ZIP archives directly.

```@example map
using TigerFetch
using CairoMakie, GeoMakie, GeometryOps
using DataFrames, DataFramesMeta, Shapefile, ZipFile

map_dir = mktempdir()
nothing # hide
```

## Counties

The county file is national; keep the counties of Minnesota (state FIPS code
27).

```@example map
county_file = tigerdownload("county"; output = map_dir)
counties = DataFrame(Shapefile.Table(county_file))
@rsubset!(counties, :STATEFP == "27")
sort!(counties, :GEOID)
first(counties[:, [:GEOID, :NAME, :ALAND, :AWATER]], 5)
```

Draw them in an orthographic projection centred on the state.

```@example map
center = GeometryOps.centroid(counties.geometry)
projection = "+proj=ortho +lon_0=$(center[1]) +lat_0=$(center[2])"

fig = Figure(size = (750, 900))
ga = GeoAxis(fig[1, 1]; dest = projection,
    xticksvisible = false, xgridvisible = false, xticks = [0],
    yticksvisible = false, ygridvisible = false, yticks = [0])
poly!(ga, counties.geometry; color = :white, alpha = 0.5,
    strokecolor = :black, strokewidth = 0.5, shading = NoShading)
save("p1.png", fig; px_per_unit = 2); nothing # hide
```

![Minnesota counties](p1.png)

## Roads

Primary and secondary roads come in one file per state.

```@example map
tigerdownload("primarysecondaryroads"; state = "MN", output = map_dir)
roads_file = joinpath(map_dir, "tl_2024_27_prisecroads.zip")
roads = DataFrame(Shapefile.Table(roads_file))
lines!(ga, roads.geometry; color = "#ffcb47", alpha = 0.75, linewidth = 0.2)
save("p2.png", fig; px_per_unit = 2); nothing # hide
```

![Minnesota counties and roads](p2.png)

## Water

Area hydrography comes in one file per county, 87 for Minnesota; save them in
a directory of their own.

```@example map
water_dir = joinpath(map_dir, "water")
using Logging # hide
with_logger(NullLogger()) do # hide
tigerdownload("areawater"; state = "MN", output = water_dir)
end # hide
water_files = readdir(water_dir; join = true)
basename.(water_files[1:3])
```

The function logs each county as it goes (`Minnesota: [1/87] Aitkin County`),
which is left out here.

Stack the files and keep water areas larger than one square kilometre
(`AWATER` is in square metres).

```@example map
water = reduce(vcat, [DataFrame(Shapefile.Table(f)) for f in water_files];
    cols = :union)
@rsubset!(water, :AWATER > 1_000_000)
poly!(ga, water.geometry; color = "#aadaff",
    strokewidth = 0.25, strokecolor = "#90caf9")
save("p3.png", fig; px_per_unit = 2); nothing # hide
```

![Minnesota counties, roads and water areas](p3.png)
