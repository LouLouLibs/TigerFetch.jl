# Command line interface

TigerFetch provides a `tigerfetch` command that downloads TIGER/Line shapefiles directly from your terminal.

## Installation

You need a working Julia installation. Then install the CLI:

```bash
julia -e 'using Pkg; Pkg.add("TigerFetch"); using TigerFetch; TigerFetch.comonicon_install()'
```

The binary is placed at `~/.julia/bin/tigerfetch`. Make sure `~/.julia/bin` is on your `PATH`.

## Usage

```bash
tigerfetch <type> [year] [--state STATE] [--county COUNTY] [--output DIR] [--force]
```

### Arguments

| Argument | Description | Default |
|----------|-------------|---------|
| `type` | Geography type (see table below) | required |
| `year` | Data year | 2024 |

### Options

| Option | Description | Default |
|--------|-------------|---------|
| `--state` | State name, abbreviation, or FIPS code | all states |
| `--county` | County name or FIPS code (requires `--state`) | all counties |
| `--output` | Output directory | current directory |
| `--force` | Re-download existing files | false |

### Geography types

| Type | Scope | Description |
|------|-------|-------------|
| `state` | national | State boundaries |
| `county` | national | County boundaries |
| `cbsa` | national | Core Based Statistical Areas |
| `urbanarea` | national | Urban Areas |
| `zipcode` | national | ZIP Code Tabulation Areas |
| `metrodivision` | national | Metropolitan Divisions |
| `primaryroads` | national | Primary roads |
| `rails` | national | Railroads |
| `cousub` | state | County subdivisions |
| `tract` | state | Census tracts |
| `place` | state | Places |
| `consolidatedcity` | state | Consolidated cities |
| `primarysecondaryroads` | state | Primary and secondary roads |
| `areawater` | county | Area hydrography |
| `linearwater` | county | Linear hydrography |
| `road` | county | Roads |

### Examples

```bash
# Download state boundaries
tigerfetch state --output tmp

# Download county subdivisions for Illinois
tigerfetch cousub --state IL --output tmp

# Download area water for all of Minnesota
tigerfetch areawater --state "Minnesota" --output tmp

# Download roads for a single county
tigerfetch road --state "MN" --county "Hennepin" --output tmp

# Force re-download of 2023 data
tigerfetch county 2023 --output tmp --force
```

### Scope behavior

- **National** types (`state`, `county`, etc.) download a single file covering the entire US. The `--state` and `--county` flags are ignored.
- **State** types (`cousub`, `tract`, etc.) download one file per state. Omitting `--state` downloads all states.
- **County** types (`areawater`, `road`, etc.) download one file per county. Omitting `--county` downloads all counties for the given state(s).
