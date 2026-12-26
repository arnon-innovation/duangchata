require "test_helper"

class TransactionTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test "new transactions get a reference number and 15 minutes to pay" do
    freeze_time do
      transaction = members(:web).transactions.create!(amount: 100, credits: 100, package: packages(:basic))

      assert transaction.pending?
      assert_match(/\APAY\d{8}\h{12}\z/, transaction.reference_number)
      assert_equal 15.minutes.to_i, transaction.time_remaining
    end
  end

  test "amount must be positive" do
    assert_not members(:web).transactions.build(amount: 0, credits: 0).valid?
    assert_not members(:web).transactions.build(amount: -100, credits: 100).valid?
  end

  test "confirming adds the credits and records when it was paid" do
    transaction = transactions(:pending)

    assert_difference -> { members(:web).reload.credits }, 100 do
      assert transaction.confirm_payment!
    end
    assert transaction.confirmed?
    assert_not_nil transaction.paid_at
  end

  test "overlapping confirmations add the credits once" do
    first = Transaction.find(transactions(:pending).id)
    second = Transaction.find(transactions(:pending).id)

    assert_difference -> { members(:web).reload.credits }, 100 do
      assert first.confirm_payment!
      assert_not second.confirm_payment!
    end
  end

  test "updating a confirmed transaction does not add credits again" do
    assert_no_difference -> { members(:web).reload.credits } do
      transactions(:confirmed).update!(promptpay_qr_data: "{}")
    end
  end

  test "an expired transaction cannot be confirmed" do
    transaction = transactions(:stale)

    assert transaction.expired?
    assert_equal 0, transaction.time_remaining
    assert_no_difference -> { members(:web).reload.credits } do
      assert_not transaction.confirm_payment!
    end
  end

  test "a cancelled transaction cannot be confirmed, nor a confirmed one cancelled" do
    transaction = transactions(:pending)
    assert transaction.cancel!
    assert_not transaction.confirm_payment!

    assert_not transactions(:confirmed).cancel!
    assert transactions(:confirmed).reload.confirmed?
  end

  test "members with an email are emailed, not messaged on LINE" do
    assert_enqueued_emails(1) { transactions(:pending).confirm_payment! }
    assert_empty @line.requests
  end

  test "LINE members without an email get a LINE message with their new balance" do
    assert_enqueued_emails(0) { transactions(:line_pending).confirm_payment! }

    request = @line.requests.sole
    assert_equal "/v2/bot/message/push", request.path
    assert_equal "U-line-member", request.body["to"]
    assert_equal "ชำระเงินสำเร็จ", request.body["messages"].sole["altText"]
    assert_includes request.body.to_s, "610 เครดิต"
  end

  test "a LINE outage does not undo the payment" do
    @line.go_offline!

    assert transactions(:line_pending).confirm_payment!
    assert_equal 610, members(:line).reload.credits
  end

  test "paid only counts confirmed transactions" do
    assert_equal [ transactions(:confirmed) ], Transaction.paid.to_a
  end
end
