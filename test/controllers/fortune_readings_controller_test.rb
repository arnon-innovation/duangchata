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

  test "opening the same reading again is free, even with no credits left" do
    sign_in members(:web)
    get monthly_fortune_readings_path
    members(:web).update!(credits: 0)

    assert_no_difference -> { FortuneReading.count } do
      get monthly_fortune_readings_path
    end
    assert_response :success
    assert_equal 0, members(:web).reload.credits
  end

  test "a new day in Thailand is a new reading" do
    sign_in members(:web)

    travel_to Time.utc(2026, 12, 26, 16, 59) do # 23:59 in Bangkok
      get daily_fortune_readings_path
    end
    travel_to Time.utc(2026, 12, 26, 17, 0) do # midnight
      assert_difference -> { members(:web).reload.credits }, -1 do
        get daily_fortune_readings_path
      end
    end
    assert_equal [ Date.new(2026, 12, 26), Date.new(2026, 12, 27) ], members(:web).fortune_readings.last(2).map(&:reading_date)
  end

  test "hovering over a link that charges does not open it" do
    sign_in members(:web)

    get profile_path
    assert_select "a[href*='fortune_readings/']", 3
    assert_select "a[href*='fortune_readings/'][data-turbo-prefetch=false]", 3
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
