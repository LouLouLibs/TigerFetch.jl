# TigerFetch.jl

`TigerFetch.jl` downloads TIGER/Line shapefiles from the US Census Bureau
([www2.census.gov/geo/tiger](https://www2.census.gov/geo/tiger)). It provides a
Julia function, [`tigerdownload`](@ref), and a command-line tool, `tigerfetch`,
with the same arguments. Files are saved as the ZIP archives the Census
publishes; the package does not read or convert them (see
[Shapefile.jl](https://github.com/JuliaGeo/Shapefile.jl) for that).

## Geographies

Each geography has a scope, which sets how many files a request downloads:
one national file, one file per state, or one file per county.

| Type | Layer | Scope | Content |
|:---|:---|:---|:---|
| `state` | `STATE` | national | States and equivalent entities |
| `county` | `COUNTY` | national | Counties and equivalent entities |
| `cbsa` | `CBSA` | national | Core-based statistical areas |
| `csa` | `CSA` | national | Combined statistical areas |
| `metrodivision` | `METDIV` | national | Metropolitan divisions |
| `urbanarea` | `UAC20` | national | Urban areas (2020 criteria) |
| `zipcode` | `ZCTA520` | national | ZIP Code tabulation areas (2020) |
| `primaryroads` | `PRIMARYROADS` | national | Primary roads |
| `rails` | `RAILS` | national | Railroads |
| `cousub` | `COUSUB` | state | County subdivisions |
| `tract` | `TRACT` | state | Census tracts |
| `place` | `PLACE` | state | Places |
| `consolidatedcity` | `CONCITY` | state | Consolidated cities |
| `primarysecondaryroads` | `PRISECROADS` | state | Primary and secondary roads |
| `areawater` | `AREAWATER` | county | Area hydrography |
| `linearwater` | `LINEARWATER` | county | Linear hydrography |
| `road` | `ROADS` | county | All roads |

The layer is the Census directory name. A file is saved as
`tl_<year>_<code>_<layer>.zip`, where the code is `us`, the two-digit state
FIPS code, or the five-digit state and county FIPS code, and the layer is in
lowercase.

## Example

```julia
using TigerFetch

tigerdownload("county")                     # tl_2024_us_county.zip
tigerdownload("tract"; state = "MN")        # tl_2024_27_tract.zip
tigerdownload("areawater"; state = "MN", county = "Hennepin")
```

The same requests from a shell:

```bash
tigerfetch county
tigerfetch tract --state MN
tigerfetch areawater --state MN --county Hennepin
```

## Years

The default year is 2024, the release the package is tested against. Other
years work when the Census uses the same layer and file names: `zipcode` needs
2020 or later (`ZCTA520`), and `urbanarea` 2024 or later (`UAC20`).

## Install

The package is in the [`loulouJL`](https://github.com/LouLouLibs/loulouJL)
registry:

```
pkg> registry add https://github.com/LouLouLibs/loulouJL
pkg> add TigerFetch
```

[Julia](man/julia.md) documents the function and its options;
[Command line](man/cli.md) installs and documents `tigerfetch`.
[Example](demo/simple_map.md) draws a map of Minnesota from downloaded files.

Report bugs on [GitHub](https://github.com/LouLouLibs/TigerFetch.jl/issues).
