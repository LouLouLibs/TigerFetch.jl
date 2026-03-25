# ABOUTME: Download tests for all TIGER/Line geography types (national, state, county)
# ABOUTME: Uses hybrid validation (size/structure checks) to verify downloaded Census shapefiles

# Include validation utilities
include("../TestRoutines/validation.jl")

@testset "Download Tests" begin


# --------------------------------------------------------------------------------------------------
    @testset "National Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the states shapefiles
    tigerdownload("state", 2024; state="MN", county="", output=test_dir, force=true)
    state_file_download = joinpath(test_dir, "tl_2024_us_state.zip")
    
    @test validate_census_file_integrity(state_file_download, "state", TOLERANCE_PARAMS["state"])

    tigerdownload("county", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    county_file_download = joinpath(test_dir, "tl_2024_us_county.zip")
    
    @test validate_census_file_integrity(county_file_download, "county", TOLERANCE_PARAMS["county"])

    tigerdownload("cbsa", 2024; output=test_dir, force=true)
    cbsa_file_download = joinpath(test_dir, "tl_2024_us_cbsa.zip")
    
    @test validate_census_file_integrity(cbsa_file_download, "cbsa", TOLERANCE_PARAMS["cbsa"])

    tigerdownload("urbanarea", 2024; output=test_dir, force=true)
    urbanarea_file_download = joinpath(test_dir, "tl_2024_us_uac20.zip")
    
    @test validate_census_file_integrity(urbanarea_file_download, "urbanarea", TOLERANCE_PARAMS["urbanarea"])

    tigerdownload("zipcode", 2024; output=test_dir, force=true)
    zipcode_file_download = joinpath(test_dir, "tl_2024_us_zcta520.zip")
    
    @test validate_census_file_integrity(zipcode_file_download, "zipcode", TOLERANCE_PARAMS["zipcode"])

    tigerdownload("metrodivision", 2024; output=test_dir, force=true)
    metrodivision_file_download = joinpath(test_dir, "tl_2024_us_metdiv.zip")
    
    @test validate_census_file_integrity(metrodivision_file_download, "metrodivision", TOLERANCE_PARAMS["metrodivision"])

    # -- rails
    tigerdownload("rails", 2024; output=test_dir, force=true)
    rails_file_download = joinpath(test_dir, "tl_2024_us_rails.zip")
    
    @test validate_census_file_integrity(rails_file_download, "rails", TOLERANCE_PARAMS["rails"])

    tigerdownload("primaryroads", 2024; output=test_dir, force=true)
    primaryroads_file_download = joinpath(test_dir, "tl_2024_us_primaryroads.zip")
    
    @test validate_census_file_integrity(primaryroads_file_download, "primaryroads", TOLERANCE_PARAMS["primaryroads"])

    end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
    @testset "State Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the county subdivisions shapefiles
    tigerdownload("cousub", 2024; state="MN", county="", output=test_dir, force=true)
    cousub_file_download = joinpath(test_dir, "tl_2024_27_cousub.zip")
    
    @test validate_census_file_integrity(cousub_file_download, "cousub", TOLERANCE_PARAMS["cousub"])

    # for all the states ... 
    tigerdownload("cousub", 2024; output=test_dir, force=false)
    cousub_file_list = [ "tl_2024_$(x[2])_cousub.zip" 
        for x in TigerFetch.get_state_list() ]
    cousub_file_list = joinpath.(test_dir, cousub_file_list)
    @test !all(isfile.(cousub_file_list)) # there should be one missing file
    @test all(.!isfile.(filter(contains("tl_2024_74_cousub.zip"), cousub_file_list))) # there should be one missing file

    cousub_file_download = filter(contains("tl_2024_28_cousub.zip"), cousub_file_list)[1]
    
    @test validate_census_file_integrity(cousub_file_download, "cousub", TOLERANCE_PARAMS["cousub"])

    # -- tracts
    tigerdownload("tract", 2024; state="27", county="", output=test_dir, force=true)
    tract_file_download = joinpath(test_dir, "tl_2024_27_tract.zip")
    
    @test validate_census_file_integrity(tract_file_download, "tract", TOLERANCE_PARAMS["tract"])

    # -- place
    tigerdownload("place", 2024; state="27", county="", output=test_dir, force=true)
    place_file_download = joinpath(test_dir, "tl_2024_27_place.zip")
    
    @test validate_census_file_integrity(place_file_download, "place", TOLERANCE_PARAMS["place"])

    # -- concity ... not all states are available
    tigerdownload("consolidatedcity", 2024; state="20", county="", output=test_dir, force=true)
    consolidatedcity_file_download = joinpath(test_dir, "tl_2024_20_concity.zip")
    
    @test validate_census_file_integrity(consolidatedcity_file_download, "consolidatedcity", TOLERANCE_PARAMS["consolidatedcity"])

    # -- roads
    tigerdownload("primarysecondaryroads", 2024; state="27", county="", output=test_dir, force=true)
    road_file_download = joinpath(test_dir, "tl_2024_27_prisecroads.zip")
    
    @test validate_census_file_integrity(road_file_download, "primarysecondaryroads", TOLERANCE_PARAMS["primarysecondaryroads"])



    end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
    @testset "County Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the areawater shapefiles
    tigerdownload("areawater", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    areawater_file_download = joinpath(test_dir, "tl_2024_27053_areawater.zip")
    
    @test validate_census_file_integrity(areawater_file_download, "areawater", TOLERANCE_PARAMS["areawater"])

    # Download the linear water  shapefiles for all of Michigan
    tigerdownload("linearwater", 2024; state="MI", output=test_dir, force=true)
    linearwater_file_list = [ "tl_2024_$(x[2])$(x[3])_linearwater.zip" 
        for x in TigerFetch.get_county_list("MI") ]
    linearwater_file_list = joinpath.(test_dir, linearwater_file_list)
    @test all(isfile.(linearwater_file_list)) # test that all the files are there

    linearwater_file_download = filter(contains("tl_2024_26089_linearwater.zip"), linearwater_file_list)[1]
    
    @test validate_census_file_integrity(linearwater_file_download, "linearwater", TOLERANCE_PARAMS["linearwater"])

    # roads
    tigerdownload("road", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    roads_file_download = joinpath(test_dir, "tl_2024_27053_roads.zip")
    
    @test validate_census_file_integrity(roads_file_download, "road", TOLERANCE_PARAMS["road"])



    end
# --------------------------------------------------------------------------------------------------


end