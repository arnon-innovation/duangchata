require "test_helper"

class PaymentVerificationServiceTest < ActiveSupport::TestCase
  test "the mock never confirms within the first two minutes" do
    20.times { assert_not check(transactions(:pending)) }
    assert transactions(:pending).reload.pending?
  end

  test "the mock confirms after two minutes" do
    travel 3.minutes do
      # Each check succeeds 80% of the time.
      assert 50.times.any? { check(transactions(:pending)) }
    end
    assert_equal 110, members(:web).reload.credits
  end

  test "production never confirms by itself until a bank is connected" do
    travel 3.minutes do
      in_production { 20.times { assert_not check(transactions(:pending)) } }
    end
    assert_equal 10, members(:web).reload.credits
  end

  test "manual confirmation adds the credits" do
    assert PaymentVerificationService.manual_confirm(transactions(:pending).id)
    assert_equal 110, members(:web).reload.credits
  end

  private

  def check(transaction)
    PaymentVerificationService.new(transaction).check_payment_status
  end
end
