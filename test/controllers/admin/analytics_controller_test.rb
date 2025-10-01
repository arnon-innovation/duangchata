require "test_helper"

class Admin::AnalyticsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_analytics_index_url
    assert_response :success
  end

  test "should get dashboard" do
    get admin_analytics_dashboard_url
    assert_response :success
  end

  test "should get transactions" do
    get admin_analytics_transactions_url
    assert_response :success
  end

  test "should get members" do
    get admin_analytics_members_url
    assert_response :success
  end
end
