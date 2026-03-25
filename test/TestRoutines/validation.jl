# ABOUTME: Census shapefile validation utilities for robust testing
# ABOUTME: Provides functions to validate downloaded Census files without hardcoded hashes

"""
    ToleranceParams

Parameters defining acceptable ranges for Census file validation.
"""
struct ToleranceParams
    min_size_mb::Float64
    max_size_mb::Float64
    min_features::Union{Int, Nothing}
    max_features::Union{Int, Nothing}
    geographic_bounds::Union{NamedTuple, Nothing}
end

"""
    validate_file_basics(filepath::String, tolerance::ToleranceParams) -> Bool

Basic file validation: existence, ZIP format, and reasonable size.
"""
function validate_file_basics(filepath::String, tolerance::ToleranceParams)
    # File must exist
    !isfile(filepath) && return false
    
    # Must be a ZIP file
    !endswith(filepath, ".zip") && return false
    
    # Size check
    size_mb = stat(filepath).size / (1024^2)
    if size_mb < tolerance.min_size_mb || size_mb > tolerance.max_size_mb
        @warn "File size $(round(size_mb, digits=2))MB outside expected range [$(tolerance.min_size_mb), $(tolerance.max_size_mb)]MB"
        return false
    end
    
    return true
end

"""
    validate_zip_structure(filepath::String) -> Bool

Validate ZIP file can be opened and contains expected shapefile components.
"""
function validate_zip_structure(filepath::String)
    try
        # Try to read ZIP file structure using unzip -t (test archive)
        result = run(pipeline(`unzip -t $filepath`, stdout=devnull, stderr=devnull))
        
        # Get file listing
        zip_contents = readchomp(`unzip -l $filepath`)
        
        # Check for essential shapefile components
        has_shp = occursin(r"\.shp$"m, zip_contents)
        has_dbf = occursin(r"\.dbf$"m, zip_contents)  
        has_shx = occursin(r"\.shx$"m, zip_contents)
        
        if !has_shp || !has_dbf || !has_shx
            @warn "Missing essential shapefile components: .shp=$has_shp, .dbf=$has_dbf, .shx=$has_shx"
            return false
        end
        
        return true
    catch e
        @warn "Failed to validate ZIP structure: $e"
        return false
    end
end

"""
    validate_census_filename(filepath::String, expected_pattern::Regex) -> Bool

Validate Census filename follows expected TIGER/Line naming convention.
"""
function validate_census_filename(filepath::String, expected_pattern::Regex)
    filename = basename(filepath)
    if !occursin(expected_pattern, filename)
        @warn "Filename '$filename' doesn't match expected pattern $expected_pattern"
        return false
    end
    return true
end

"""
    validate_census_file_integrity(filepath::String, file_type::String, tolerance::ToleranceParams) -> Bool

Comprehensive validation of a Census shapefile using the hybrid approach.
"""
function validate_census_file_integrity(filepath::String, file_type::String, tolerance::ToleranceParams)
    @info "Validating $file_type file: $(basename(filepath))"
    
    # 1. Basic file validation
    if !validate_file_basics(filepath, tolerance)
        @error "Basic file validation failed"
        return false
    end
    
    # 2. ZIP structure validation
    if !validate_zip_structure(filepath)
        @error "ZIP structure validation failed"
        return false
    end
    
    # 3. Filename pattern validation
    expected_patterns = Dict(
        "state" => r"tl_\d{4}_us_state\.zip$",
        "county" => r"tl_\d{4}_us_county\.zip$",
        "cbsa" => r"tl_\d{4}_us_cbsa\.zip$",
        "urbanarea" => r"tl_\d{4}_us_uac20\.zip$",
        "zipcode" => r"tl_\d{4}_us_zcta520\.zip$",
        "metrodivision" => r"tl_\d{4}_us_metdiv\.zip$",
        "rails" => r"tl_\d{4}_us_rails\.zip$",
        "primaryroads" => r"tl_\d{4}_us_primaryroads\.zip$",
        "cousub" => r"tl_\d{4}_\d{2}_cousub\.zip$",
        "tract" => r"tl_\d{4}_\d{2}_tract\.zip$",
        "place" => r"tl_\d{4}_\d{2}_place\.zip$",
        "consolidatedcity" => r"tl_\d{4}_\d{2}_concity\.zip$",
        "primarysecondaryroads" => r"tl_\d{4}_\d{2}_prisecroads\.zip$",
        "areawater" => r"tl_\d{4}_\d{5}_areawater\.zip$",
        "linearwater" => r"tl_\d{4}_\d{5}_linearwater\.zip$",
        "road" => r"tl_\d{4}_\d{5}_roads\.zip$"
    )
    
    if haskey(expected_patterns, file_type)
        if !validate_census_filename(filepath, expected_patterns[file_type])
            @error "Filename validation failed"
            return false
        end
    end
    
    @info "✓ File validation passed for $file_type"
    return true
end

# Define tolerance parameters for different geography types
# Updated based on actual 2024 Census data observations
const TOLERANCE_PARAMS = Dict(
    # National geographies
    "state" => ToleranceParams(5.0, 50.0, 48, 55, nothing),  # State file was ~9.5MB
    "county" => ToleranceParams(75.0, 150.0, 3000, 3300, nothing),  # ~3100 counties
    "cbsa" => ToleranceParams(25.0, 60.0, 350, 420, nothing),  # ~380 CBSAs
    "urbanarea" => ToleranceParams(60.0, 100.0, 4500, 5500, nothing),  # ~5000 urban areas
    "zipcode" => ToleranceParams(400.0, 700.0, 30000, 35000, nothing),  # ~33k ZIP codes
    "metrodivision" => ToleranceParams(0.5, 5.0, 25, 35, nothing),  # ~30 metro divisions
    "rails" => ToleranceParams(25.0, 150.0, nothing, nothing, nothing),  # Rails was ~32MB
    "primaryroads" => ToleranceParams(25.0, 150.0, nothing, nothing, nothing),  # Primary roads was ~43MB
    
    # State geographies (examples for typical states)
    "cousub" => ToleranceParams(5.0, 50.0, 50, 2000, nothing),  # Varies widely by state
    "tract" => ToleranceParams(5.0, 100.0, 200, 5000, nothing),  # MN tract was ~7.15MB
    "place" => ToleranceParams(2.0, 50.0, 100, 3000, nothing),  # MN place was ~3.96MB
    "consolidatedcity" => ToleranceParams(0.01, 10.0, 0, 50, nothing),  # KS was ~0.02MB
    "primarysecondaryroads" => ToleranceParams(2.0, 200.0, nothing, nothing, nothing),  # MN was ~3.9MB
    
    # County geographies (examples for typical counties)
    "areawater" => ToleranceParams(0.1, 50.0, 0, 5000, nothing),  # Varies by geography
    "linearwater" => ToleranceParams(0.01, 100.0, 0, 10000, nothing),  # Varies widely by county
    "road" => ToleranceParams(0.1, 200.0, 100, 50000, nothing)  # Varies widely by county
)