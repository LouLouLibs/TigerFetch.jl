# TigerFetch

This package downloads TIGER/Line shapefiles from the US Census Bureau FTP server.

This was written for personal use and to learn about julia's capabilities to generate cli tools.
Thus the package is fairly lean and does not convert shapefiles into dataframes or GeoJSON.
The package has only been tested for the 2024 files, but could be extended to accomodate other vintages.
For serious use, you'd probably be better off using [tigris](https://github.com/walkerke/tigris)

What the package does is provide a convenient interface to pull file from the Census. 
You can always check what is directly available on the [ftp server.](https://www2.census.gov/geo/tiger)



## Installation

You can either use the package through the command line (and stay away from julia) or you can use it from within julia.


#### Command line tool
Install the command line tool (you need a julia installation for this)
```bash
git clone https://github.com/LouLouLibs/TigerFetch.jl.git ~/.local/share/julia/TigerFetch.jl
cd ~/.local/share/julia/TigerFetch.jl && julia --project deps/build.jl
```

The binary will available at `~/.julia/bin/tigerfetch` but also depends on the downloaded packages.
An easier way is to install the package directly from julia. 

#### Julia package


`TigerFetch.jl` is a registered package. 
You can install from the my julia registry [`loulouJL`](https://github.com/LouLouLibs/loulouJL) via the julia package manager:
```julia
> using Pkg, LocalRegistry
> pkg"registry add https://github.com/LouLouLibs/loulouJL.git"
> Pkg.add("TigerFetch")
```

If you don't want to add a new registry, you can install it directly from github:
```julia
> import Pkg; Pkg.add(url="https://github.com/LouLouLibs/TigerFetch.jl", rev="main")
```


Then install the cli tool with
```julia
using TigerFetch; TigerFetch.comonicon_install()
```



## Usage

#### Command line tool

You can use it 
```bash
~/.julia/bin/tigerfetch --help
~/.julia/bin/tigerfetch state --output tmp
~/.julia/bin/tigerfetch cousub --state IL --output tmp 
~/.julia/bin/tigerfetch areawater --state "Minnesota" --output tmp # 10,000 lakes
~/.julia/bin/tigerfetch areawater --state "MN" --county "Hennepin" --output tmp 
```


#### Julia package

Look at the [documentation](https://louloulibs.github.io/TigerFetch.jl/dev/), which lists the available geographies, or at the test suite (specifically `UnitTests/downloads.jl`).




[![CI](https://github.com/LouLouLibs/TigerFetch.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/LouLouLibs/TigerFetch.jl/actions/workflows/CI.yml)
[![Lifecycle:Experimental](https://img.shields.io/badge/Lifecycle-Experimental-339999)](https://github.com/louloulibs/Prototypes.jl/actions/workflows/CI.yml)
[![codecov](https://codecov.io/gh/louloulibs/TigerFetch.jl/graph/badge.svg?token=OZRTOQU9H6)](https://codecov.io/gh/louloulibs/TigerFetch.jl)

[![][docs-latest-img]][docs-latest-url]



[docs-latest-img]: https://img.shields.io/badge/docs-latest-blue.svg
[docs-latest-url]: https://louloulibs.github.io/TigerFetch.jl/
