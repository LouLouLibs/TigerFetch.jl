# Using TigerFetch from Julia

The main entry point is the [`tigerdownload`](@ref) function.

## Installation

`TigerFetch.jl` is registered in the [`loulouJL`](https://github.com/LouLouLibs/loulouJL) registry:

```julia
using Pkg, LocalRegistry
pkg"registry add https://github.com/LouLouLibs/loulouJL.git"
Pkg.add("TigerFetch")
```

Or install directly from GitHub:
```julia
import Pkg; Pkg.add(url="https://github.com/louloulibs/TigerFetch.jl")
```

## Basic usage

```julia
using TigerFetch

# Download state boundaries (national file)
tigerdownload("state")

# Download county subdivisions for California
tigerdownload("cousub"; state="CA")

# Download census tracts for a specific state using FIPS code
tigerdownload("tract"; state="27", output="/path/to/data")

# Download area water for a specific county
tigerdownload("areawater"; state="MN", county="Hennepin", output="tmp")

# Force re-download of existing files
tigerdownload("county"; output="tmp", force=true)
```

## Geography scopes

Geographies are organized into three scopes that determine how files are downloaded:

### National scope
A single file covers the entire US. The `state` and `county` arguments are ignored.

```julia
tigerdownload("state")          # one file: tl_2024_us_state.zip
tigerdownload("county")         # one file: tl_2024_us_county.zip
tigerdownload("cbsa")           # Core Based Statistical Areas
tigerdownload("urbanarea")      # Urban Areas
tigerdownload("zipcode")        # ZIP Code Tabulation Areas
tigerdownload("metrodivision")  # Metropolitan Divisions
tigerdownload("primaryroads")   # Primary roads
tigerdownload("rails")          # Railroads
```

### State scope
One file per state. Omit `state` to download all states.

```julia
tigerdownload("cousub"; state="IL")                # County subdivisions
tigerdownload("tract"; state="CA")                 # Census tracts
tigerdownload("place"; state="27")                 # Places (using FIPS)
tigerdownload("primarysecondaryroads"; state="MN") # Primary & secondary roads
tigerdownload("consolidatedcity"; state="KS")      # Consolidated cities
```

### County scope
One file per county. Requires `state`; omit `county` to download all counties in the state.

```julia
tigerdownload("areawater"; state="MN", county="Hennepin")  # Area hydrography
tigerdownload("linearwater"; state="MI")                    # All MI counties
tigerdownload("road"; state="MN", county="Hennepin")        # Roads
```

## State and county identifiers

States can be specified by name, abbreviation, or FIPS code:
```julia
tigerdownload("tract"; state="Minnesota")  # full name
tigerdownload("tract"; state="MN")         # abbreviation
tigerdownload("tract"; state="27")         # FIPS code
```

Counties can be specified by name or FIPS code (common suffixes like "County" or "Parish" are stripped automatically):
```julia
tigerdownload("road"; state="MN", county="Hennepin")        # name
tigerdownload("road"; state="MN", county="Hennepin County")  # also works
tigerdownload("road"; state="MN", county="053")              # FIPS code
```

## Options

| Keyword | Type | Default | Description |
|---------|------|---------|-------------|
| `state` | `String` | `""` | State identifier |
| `county` | `String` | `""` | County identifier (requires `state`) |
| `output` | `String` | `pwd()` | Output directory |
| `force` | `Bool` | `false` | Re-download existing files |
| `verbose` | `Bool` | `false` | Print detailed progress |

## Working with downloaded files

TigerFetch downloads ZIP archives containing shapefiles (`.shp`, `.dbf`, `.shx`, `.prj`, etc.). Use [Shapefile.jl](https://github.com/JuliaGeo/Shapefile.jl) to read them:

```julia
using Shapefile, DataFrames
df = Shapefile.Table("tl_2024_us_county.zip") |> DataFrame
```

See the [demo](@ref "Drawing a simple map") for a complete mapping example with CairoMakie.
