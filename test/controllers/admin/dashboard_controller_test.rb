require "test_helper"

class Admin::DashboardControllerTest < ActionDispatch::IntegrationTest
  # The admin pages exist but have no real access control yet. Add that before adding routes.
  test "admin pages are not reachable" do
    %w[/admin /admin/dashboard /admin/analytics].each do |path|
      get path
      assert_response :not_found
    end
  end
end
