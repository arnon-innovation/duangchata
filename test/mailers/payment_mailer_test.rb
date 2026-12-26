require "test_helper"

class PaymentMailerTest < ActionMailer::TestCase
  test "payment_success" do
    mail = PaymentMailer.payment_success(transactions(:confirmed))

    assert_equal [ "somchai@example.com" ], mail.to
    assert_equal [ "noreply@ounrakfate.com" ], mail.from
    assert_includes mail.subject, "600 เครดิต"
    [ mail.html_part, mail.text_part ].each { |part| assert_includes part.decoded.force_encoding("UTF-8"), "PAY-CONFIRMED" }
  end

  test "credit_low" do
    mail = PaymentMailer.credit_low(members(:web))

    assert_includes mail.subject, "10 เครดิต"
    [ mail.html_part, mail.text_part ].each { |part| assert_includes part.decoded.force_encoding("UTF-8"), "โบนัส 20%" }
  end
end
