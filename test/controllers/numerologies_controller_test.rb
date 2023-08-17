require "test_helper"

class NumerologiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @numerology = numerologies(:one)
  end

  test "should get index" do
    get numerologies_url
    assert_response :success
  end

  test "should get new" do
    get new_numerology_url
    assert_response :success
  end

  test "should create numerology" do
    assert_difference("Numerology.count") do
      post numerologies_url, params: { numerology: { datetime: @numerology.datetime, name: @numerology.name } }
    end

    assert_redirected_to numerology_url(Numerology.last)
  end

  test "should show numerology" do
    get numerology_url(@numerology)
    assert_response :success
  end

  test "should get edit" do
    get edit_numerology_url(@numerology)
    assert_response :success
  end

  test "should update numerology" do
    patch numerology_url(@numerology), params: { numerology: { datetime: @numerology.datetime, name: @numerology.name } }
    assert_redirected_to numerology_url(@numerology)
  end

  test "should destroy numerology" do
    assert_difference("Numerology.count", -1) do
      delete numerology_url(@numerology)
    end

    assert_redirected_to numerologies_url
  end
end
