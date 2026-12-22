# Command line

`tigerfetch` runs [`tigerdownload`](@ref) from a shell. It takes the same
arguments, except `verbose`, and behaves the same way (see [Julia](julia.md)
for scopes and for how states and counties are matched).

## Install

Install the package (see [Julia](julia.md#Install)), then the command:

```julia
using TigerFetch
TigerFetch.comonicon_install()
```

This writes the script `~/.julia/bin/tigerfetch`; add `~/.julia/bin` to your
`PATH`. The script calls the Julia executable that ran the installation: run
the installation again if that version of Julia is removed.

## Usage

```
tigerfetch <type> [year] [--state STATE] [--county COUNTY]
           [--output DIR] [--force]
```

| Argument | Default | Description |
|:---|:---|:---|
| `type` | required | Geography (see the [table](../index.md#Geographies)) |
| `year` | 2024 | TIGER/Line release |
| `--state` | all | State name, USPS abbreviation or two-digit FIPS code |
| `--county` | all | County name or three-digit FIPS code; needs `--state` |
| `--output` | current directory | Directory for the files |
| `--force` | off | Download files that already exist |

`tigerfetch --help` prints the same summary.

## Examples

```bash
tigerfetch state --output data                  # national file
tigerfetch cousub --state IL --output data      # one state
tigerfetch tract 2023 --state 27 --output data  # 2023 release
tigerfetch areawater --state Minnesota          # every county in the state
tigerfetch road --state MN --county Hennepin
tigerfetch county --output data --force
```

Quote names that contain a space: `--county "Lac qui Parle"`.
