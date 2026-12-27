class PaymentVerificationService
  # Confirms a payment by hand, from the Rails console, after checking the bank account.
  def self.manual_confirm(transaction_id)
    transaction = Transaction.find(transaction_id)
    Rails.logger.info("Manual payment confirmation for #{transaction.reference_number}")
    transaction.confirm_payment!
  end

  def initialize(transaction)
    @transaction = transaction
  end

  # Returns true only when this check is the one that confirmed the payment.
  def check_payment_status
    return false if !@transaction.pending? || @transaction.expired?
    return false unless paid?

    @transaction.confirm_payment!.tap do |confirmed|
      Rails.logger.info("Payment confirmed for transaction #{@transaction.reference_number}") if confirmed
    end
  end

  private

  # Connect the bank or payment gateway here: look the payment up by reference number and
  # compare the amount. Until then production always answers "not paid".
  def paid?
    Rails.env.local? && mock_paid?
  end

  # Succeeds on 80% of checks, starting two minutes after the transaction was created.
  def mock_paid?
    @transaction.created_at <= 2.minutes.ago && rand(100) < 80
  end
end
