require "test_helper"

class FortuneReadingsControllerTest < ActionDispatch::IntegrationTest
  test "requires signing in" do
    get fortune_readings_path
    assert_redirected_to new_session_path
  end

  { daily: 1, weekly: 2, monthly: 3 }.each do |type, cost|
    test "#{type} reading costs #{cost}" do
      sign_in members(:web)
      assert_difference -> { members(:web).reload.credits }, -cost do
        get polymorphic_path([ type, :fortune_readings ])
      end
      assert_response :success
      assert members(:web).fortune_readings.exists?(reading_type: type)
    end
  end

  test "sends members without credits to the payment page" do
    members(:web).update!(credits: 0)
    sign_in members(:web)

    get daily_fortune_readings_path
    assert_redirected_to payments_path
  end

  test "lists and shows past readings" do
    sign_in members(:web)

    get fortune_readings_path
    assert_response :success
    get fortune_reading_path(fortune_readings(:past))
    assert_response :success
  end
end
