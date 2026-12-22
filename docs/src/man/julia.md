# Julia

[`tigerdownload`](@ref) downloads the files of one geography for one year.

## Install

`TigerFetch.jl` is in the [`loulouJL`](https://github.com/LouLouLibs/loulouJL)
registry. Add the registry once, then the package:

```
pkg> registry add https://github.com/LouLouLibs/loulouJL
pkg> add TigerFetch
```

Or, without the registry, the development version:

```julia
using Pkg
Pkg.add(url = "https://github.com/LouLouLibs/TigerFetch.jl", rev = "main")
```

## Usage

```julia
tigerdownload(type, year = 2024;
              state = "", county = "", output = pwd(),
              force = false, verbose = false)
```

`type` is one of the geographies listed on the [home page](../index.md),
in any case. `year` is the TIGER/Line release.

| Keyword | Default | Description |
|:---|:---|:---|
| `state` | `""` | State name, USPS abbreviation or two-digit FIPS code |
| `county` | `""` | County name or three-digit FIPS code; needs `state` |
| `output` | `pwd()` | Directory for the files |
| `force` | `false` | Download files that already exist in `output` |
| `verbose` | `false` | Log each file checked or downloaded (county scope only) |

```julia
using TigerFetch

tigerdownload("state")                           # one national file
tigerdownload("cousub"; state = "IL")            # one file
tigerdownload("tract", 2023; state = "27")       # 2023 release
tigerdownload("road"; state = "MN", county = "053", output = "data")
tigerdownload("county"; output = "data", force = true)
```

A file already in `output` is not downloaded again unless `force = true`. A
failed download is tried three times, after waits of 2 and 4 seconds.

## Scope

The scope of the geography (see the [table](../index.md#Geographies)) decides
which keywords are used.

**National.** One file for the country. `state` and `county` are ignored, with
a warning. The function returns the path of the file.

**State.** One file per state. With `state`, the file of that state; without
it, the files of every state and equivalent entity (see below). `county` is
ignored, with a warning.

**County.** One file per county. With `state` and `county`, the file of that
county; with `state` alone, the files of every county in the state; with
neither, the files of every county in the country. `county` without `state`
is an error.

When a request covers several files, each is logged with its position
(`Minnesota: [3/87] Becker County`). State and county requests log a file
that fails to download and go on with the others; they return `nothing`. A
national request throws the error.

For state geographies the `output` directory must already exist; national and
county requests create it.

## States and counties

States are matched on their name, USPS abbreviation or FIPS code, ignoring
case:

```julia
tigerdownload("tract"; state = "Minnesota")
tigerdownload("tract"; state = "mn")
tigerdownload("tract"; state = "27")
```

Counties are matched within the state on their name or three-digit FIPS code,
ignoring case. The suffixes County, Parish, Borough, Census Area,
Municipality and Municipio may be left out:

```julia
tigerdownload("road"; state = "MN", county = "Hennepin")
tigerdownload("road"; state = "MN", county = "Hennepin County")
tigerdownload("road"; state = "MN", county = "053")
```

The lists of states and counties are the Census Bureau's 2020 reference files
(`national_state2020.txt` and `national_county2020.txt`), shipped with the
package as an artifact. "Every state" is the 57 entries of that list: the 50
states, the District of Columbia, Puerto Rico and five island areas (American
Samoa, Guam, the Northern Mariana Islands, the U.S. Minor Outlying Islands and
the U.S. Virgin Islands). Areas for which the Census publishes no file fail
and are skipped; `cousub` leaves out the Minor Outlying Islands.

Counties that changed after 2020 are not in the list. In particular,
Connecticut's releases from 2022 on use planning regions instead of counties,
so county-scope requests for Connecticut fail for those years.

## Reading the files

The files are ZIP archives that hold the shapefile (`.shp`, `.shx`, `.dbf`,
`.prj` and others). [Shapefile.jl](https://github.com/JuliaGeo/Shapefile.jl)
reads them directly when [ZipFile.jl](https://github.com/fhs/ZipFile.jl) is
loaded:

```julia
using Shapefile, ZipFile, DataFrames

counties = DataFrame(Shapefile.Table("tl_2024_us_county.zip"))
```

The [example](../demo/simple_map.md) draws a map from these files with
CairoMakie and GeoMakie.
