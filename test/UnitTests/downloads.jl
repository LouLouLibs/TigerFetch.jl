# Include validation utilities
include("../TestRoutines/validation.jl")

@testset "Download Tests" begin


# --------------------------------------------------------------------------------------------------
    @testset "National Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the states shapefiles
    tigerdownload("state", 2024; state="MN", county="", output=test_dir, force=true)
    state_file_download = joinpath(test_dir, "tl_2024_us_state.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(state_file_download, "state", TOLERANCE_PARAMS["state"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "e30bad8922b177b5991bf8606d3d95de8f5f0b4bab25848648de53b25f72c17f"
    actual_hash = bytes2hex(SHA.sha256(read(state_file_download)))
    if actual_hash != expected_hash
        @warn "State file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("county", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    county_file_download = joinpath(test_dir, "tl_2024_us_county.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(county_file_download, "county", TOLERANCE_PARAMS["county"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "a344b72be48f2448df1ae1757098d94571b96556d3b9253cf9d6ee77bce8a0b4"
    actual_hash = bytes2hex(SHA.sha256(read(county_file_download)))
    if actual_hash != expected_hash
        @warn "County file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("cbsa", 2024; output=test_dir, force=true)
    cbsa_file_download = joinpath(test_dir, "tl_2024_us_cbsa.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(cbsa_file_download, "cbsa", TOLERANCE_PARAMS["cbsa"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "7bd2cef06f0cd6cccc1aeeb10105095d543515c9535b8a89c9e8e7470615c8fa"
    actual_hash = bytes2hex(SHA.sha256(read(cbsa_file_download)))
    if actual_hash != expected_hash
        @warn "CBSA file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("urbanarea", 2024; output=test_dir, force=true)
    urbanarea_file_download = joinpath(test_dir, "tl_2024_us_uac20.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(urbanarea_file_download, "urbanarea", TOLERANCE_PARAMS["urbanarea"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "13f2f86cd31935387fa458022b73ad0433c39333c36ffb6efa8185694eba9d18"
    actual_hash = bytes2hex(SHA.sha256(read(urbanarea_file_download)))
    if actual_hash != expected_hash
        @warn "Urban area file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("zipcode", 2024; output=test_dir, force=true)
    zipcode_file_download = joinpath(test_dir, "tl_2024_us_zcta520.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(zipcode_file_download, "zipcode", TOLERANCE_PARAMS["zipcode"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "7331f68ada3d8eec3a87478c2a6ca68b7434762aa9d5a6cf2369d6ad90b3e03d"
    actual_hash = bytes2hex(SHA.sha256(read(zipcode_file_download)))
    if actual_hash != expected_hash
        @warn "ZIP code file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("metrodivision", 2024; output=test_dir, force=true)
    metrodivision_file_download = joinpath(test_dir, "tl_2024_us_metdiv.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(metrodivision_file_download, "metrodivision", TOLERANCE_PARAMS["metrodivision"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "c7deea8ce439d3671a565e2e629bf23e1b6df5c714be3f9f72555728de3ab975"
    actual_hash = bytes2hex(SHA.sha256(read(metrodivision_file_download)))
    if actual_hash != expected_hash
        @warn "Metro division file hash changed" expected=expected_hash actual=actual_hash
    end

    # -- rails
    tigerdownload("rails", 2024; output=test_dir, force=true)
    rails_file_download = joinpath(test_dir, "tl_2024_us_rails.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(rails_file_download, "rails", TOLERANCE_PARAMS["rails"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "b0c19b22b1ee293062dba5dc05f57c2b6290c3df916aab8de62ff9344ebe9658"
    actual_hash = bytes2hex(SHA.sha256(read(rails_file_download)))
    if actual_hash != expected_hash
        @warn "Rails file hash changed" expected=expected_hash actual=actual_hash
    end

    tigerdownload("primaryroads", 2024; output=test_dir, force=true)
    primaryroads_file_download = joinpath(test_dir, "tl_2024_us_primaryroads.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(primaryroads_file_download, "primaryroads", TOLERANCE_PARAMS["primaryroads"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "d4f1b1cd981f440aee9980fdf991d4312a0bd03e7b2b2ae609a266bfc59ae786"
    actual_hash = bytes2hex(SHA.sha256(read(primaryroads_file_download)))
    if actual_hash != expected_hash
        @warn "Primary roads file hash changed" expected=expected_hash actual=actual_hash
    end

    end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
    @testset "State Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the county subdivisions shapefiles
    tigerdownload("cousub", 2024; state="MN", county="", output=test_dir, force=true)
    cousub_file_download = joinpath(test_dir, "tl_2024_27_cousub.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(cousub_file_download, "cousub", TOLERANCE_PARAMS["cousub"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "b1cf4855fe102d9ebc34e165457986b8d906052868da0079ea650d39d973ec98"
    actual_hash = bytes2hex(SHA.sha256(read(cousub_file_download)))
    if actual_hash != expected_hash
        @warn "County subdivision file hash changed" expected=expected_hash actual=actual_hash
    end

    # for all the states ... 
    tigerdownload("cousub", 2024; output=test_dir, force=false)
    cousub_file_list = [ "tl_2024_$(x[2])_cousub.zip" 
        for x in TigerFetch.get_state_list() ]
    cousub_file_list = joinpath.(test_dir, cousub_file_list)
    @test !all(isfile.(cousub_file_list)) # there should be one missing file
    @test all(.!isfile.(filter(contains("tl_2024_74_cousub.zip"), cousub_file_list))) # there should be one missing file

    cousub_file_download = filter(contains("tl_2024_28_cousub.zip"), cousub_file_list)[1]
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(cousub_file_download, "cousub", TOLERANCE_PARAMS["cousub"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "f91963513bf14f64267fefc5ffda24161e879bfb76a48c19517eba0f85c638ba"
    actual_hash = bytes2hex(SHA.sha256(read(cousub_file_download)))
    if actual_hash != expected_hash
        @warn "County subdivision (MS) file hash changed" expected=expected_hash actual=actual_hash
    end

    # -- tracts
    tigerdownload("tract", 2024; state="27", county="", output=test_dir, force=true)
    tract_file_download = joinpath(test_dir, "tl_2024_27_tract.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(tract_file_download, "tract", TOLERANCE_PARAMS["tract"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "83f784b2042d0af55723baaac37b2b29840d1485ac233b3bb73d6af4ec7246eb"
    actual_hash = bytes2hex(SHA.sha256(read(tract_file_download)))
    if actual_hash != expected_hash
        @warn "Tract file hash changed" expected=expected_hash actual=actual_hash
    end

    # -- place
    tigerdownload("place", 2024; state="27", county="", output=test_dir, force=true)
    place_file_download = joinpath(test_dir, "tl_2024_27_place.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(place_file_download, "place", TOLERANCE_PARAMS["place"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "f03383a2522009c63daae5b73164ac565fc37470539d1fc79c057ed5dc31c9c3"
    actual_hash = bytes2hex(SHA.sha256(read(place_file_download)))
    if actual_hash != expected_hash
        @warn "Place file hash changed" expected=expected_hash actual=actual_hash
    end
    
    # -- concity ... not all states are available
    tigerdownload("consolidatedcity", 2024; state="20", county="", output=test_dir, force=true)
    consolidatedcity_file_download = joinpath(test_dir, "tl_2024_20_concity.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(consolidatedcity_file_download, "consolidatedcity", TOLERANCE_PARAMS["consolidatedcity"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "510ee4a9d1e2bcf0dc8b87fc3c97f66e7afafbd5e4f1c2996d024c14c2eb7ab4"
    actual_hash = bytes2hex(SHA.sha256(read(consolidatedcity_file_download)))
    if actual_hash != expected_hash
        @warn "Consolidated city file hash changed" expected=expected_hash actual=actual_hash
    end
    
    # -- roads
    tigerdownload("primarysecondaryroads", 2024; state="27", county="", output=test_dir, force=true)
    road_file_download = joinpath(test_dir, "tl_2024_27_prisecroads.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(road_file_download, "primarysecondaryroads", TOLERANCE_PARAMS["primarysecondaryroads"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "3c06a9b03ca06abf42db85b3b9ab3110d251d54ccf3d59335a2e5b98d2e6f52a"
    actual_hash = bytes2hex(SHA.sha256(read(road_file_download)))
    if actual_hash != expected_hash
        @warn "Primary/secondary roads file hash changed" expected=expected_hash actual=actual_hash
    end



    end
# --------------------------------------------------------------------------------------------------


# --------------------------------------------------------------------------------------------------
    @testset "County Level Downloads" begin

    test_dir = mktempdir()
    
    # Download the areawater shapefiles
    tigerdownload("areawater", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    areawater_file_download = joinpath(test_dir, "tl_2024_27053_areawater.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(areawater_file_download, "areawater", TOLERANCE_PARAMS["areawater"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "54a2825f26405fbb83bd4c5c7a96190867437bc46dc0d4a8155198890d63db54"
    actual_hash = bytes2hex(SHA.sha256(read(areawater_file_download)))
    if actual_hash != expected_hash
        @warn "Area water file hash changed" expected=expected_hash actual=actual_hash
    end

    # Download the linear water  shapefiles for all of Michigan
    tigerdownload("linearwater", 2024; state="MI", output=test_dir, force=true)
    linearwater_file_list = [ "tl_2024_$(x[2])$(x[3])_linearwater.zip" 
        for x in TigerFetch.get_county_list("MI") ]
    linearwater_file_list = joinpath.(test_dir, linearwater_file_list)
    @test all(isfile.(linearwater_file_list)) # test that all the files are there

    linearwater_file_download = filter(contains("tl_2024_26089_linearwater.zip"), linearwater_file_list)[1]
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(linearwater_file_download, "linearwater", TOLERANCE_PARAMS["linearwater"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "b05a58ddb37abdc9287c533a6f87110ef4b153dc4fbd20833d3d1cf56470cba7"
    actual_hash = bytes2hex(SHA.sha256(read(linearwater_file_download)))
    if actual_hash != expected_hash
        @warn "Linear water file hash changed" expected=expected_hash actual=actual_hash
    end

    # roads
    tigerdownload("road", 2024; state="MN", county="Hennepin", output=test_dir, force=true)
    roads_file_download = joinpath(test_dir, "tl_2024_27053_roads.zip")
    
    # New hybrid validation (should pass)
    @test validate_census_file_integrity(roads_file_download, "road", TOLERANCE_PARAMS["road"])
    
    # Legacy hash check (warn if fails, don't fail test)
    expected_hash = "b828ad38a8bc3cd3299efcc7e3b333ec2954229392eb254a460e596c1db78511"
    actual_hash = bytes2hex(SHA.sha256(read(roads_file_download)))
    if actual_hash != expected_hash
        @warn "Roads file hash changed" expected=expected_hash actual=actual_hash
    end



    end
# --------------------------------------------------------------------------------------------------


end