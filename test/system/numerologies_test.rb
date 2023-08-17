require "application_system_test_case"

class NumerologiesTest < ApplicationSystemTestCase
  setup do
    @numerology = numerologies(:one)
  end

  test "visiting the index" do
    visit numerologies_url
    assert_selector "h1", text: "Numerologies"
  end

  test "should create numerology" do
    visit numerologies_url
    click_on "New numerology"

    fill_in "Datetime", with: @numerology.datetime
    fill_in "Name", with: @numerology.name
    click_on "Create Numerology"

    assert_text "Numerology was successfully created"
    click_on "Back"
  end

  test "should update Numerology" do
    visit numerology_url(@numerology)
    click_on "Edit this numerology", match: :first

    fill_in "Datetime", with: @numerology.datetime
    fill_in "Name", with: @numerology.name
    click_on "Update Numerology"

    assert_text "Numerology was successfully updated"
    click_on "Back"
  end

  test "should destroy Numerology" do
    visit numerology_url(@numerology)
    click_on "Destroy this numerology", match: :first

    assert_text "Numerology was successfully destroyed"
  end
end
