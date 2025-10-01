require "test_helper"

class PaymentMailerTest < ActionMailer::TestCase
  test "payment_success" do
    mail = PaymentMailer.payment_success
    assert_equal "Payment success", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end

  test "credit_low" do
    mail = PaymentMailer.credit_low
    assert_equal "Credit low", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
