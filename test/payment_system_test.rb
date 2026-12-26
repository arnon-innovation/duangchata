require "test_helper"

# The whole journey: run out of credits, top up, then spend the new credits.
class PaymentSystemTest < ActionDispatch::IntegrationTest
  test "a member tops up and uses the credits for a reading" do
    member = members(:web)
    member.update!(credits: 0)
    sign_in member

    get daily_fortune_readings_path
    assert_redirected_to payments_path

    post payments_path, params: { package_id: packages(:basic).id }
    transaction = member.transactions.recent.first
    follow_redirect!
    assert_select "img[alt='PromptPay QR Code']"

    get check_status_payment_path(transaction)
    assert_equal "pending", response.parsed_body["status"]

    travel 3.minutes do
      # The development/test mock succeeds on 80% of checks after two minutes.
      confirmed = 50.times.any? do
        get check_status_payment_path(transaction)
        response.parsed_body["status"] == "confirmed"
      end
      assert confirmed
      assert_equal 100, member.reload.credits

      get daily_fortune_readings_path
      assert_response :success
      assert_equal 99, member.reload.credits
    end
  end
end
