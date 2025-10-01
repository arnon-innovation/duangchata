require "test_helper"

class FortuneReadingsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get fortune_readings_index_url
    assert_response :success
  end

  test "should get show" do
    get fortune_readings_show_url
    assert_response :success
  end

  test "should get daily" do
    get fortune_readings_daily_url
    assert_response :success
  end

  test "should get weekly" do
    get fortune_readings_weekly_url
    assert_response :success
  end

  test "should get monthly" do
    get fortune_readings_monthly_url
    assert_response :success
  end
end
