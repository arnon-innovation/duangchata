class PaymentVerificationService
  # Note: This is a mock service for demonstration
  # In production, you would integrate with actual bank APIs or payment gateways
  # that support PromptPay transaction verification
  
  def initialize(transaction)
    @transaction = transaction
  end

  def verify_payment
    # Mock verification logic
    # In real implementation, you would:
    # 1. Call bank API with transaction reference
    # 2. Check if payment amount matches
    # 3. Verify payment timestamp is within valid range
    
    case Rails.env
    when 'development', 'test'
      # Mock successful verification for development
      mock_verification
    when 'production'
      # Real verification would go here
      real_bank_api_verification
    else
      false
    end
  end

  def check_payment_status
    return false unless @transaction.pending?
    return false if @transaction.expired?
    
    # In production, implement actual bank API call
    if verify_payment
      @transaction.confirm_payment!
      Rails.logger.info("Payment confirmed for transaction #{@transaction.reference_number}")
      true
    else
      false
    end
  end

  private

  def mock_verification
    # Mock logic: randomly succeed after some time for testing
    return false if @transaction.created_at > 2.minutes.ago
    
    # 80% success rate for testing
    rand(100) < 80
  end

  def real_bank_api_verification
    # Example implementation for actual bank API
    # Replace with actual bank API endpoints and credentials
    
    begin
      # Example: Call bank API
      # response = bank_api_client.check_transaction(
      #   reference: @transaction.reference_number,
      #   amount: @transaction.amount,
      #   account: ENV['PROMPTPAY_ID']
      # )
      # 
      # response.success? && response.amount == @transaction.amount
      
      # For now, return false to require manual confirmation in production
      false
      
    rescue => e
      Rails.logger.error("Bank API verification failed: #{e.message}")
      false
    end
  end

  # Manual confirmation method for admin use
  def self.manual_confirm(transaction_id, admin_user = nil)
    transaction = Transaction.find(transaction_id)
    return false unless transaction.pending?
    
    Rails.logger.info("Manual payment confirmation by #{admin_user&.email || 'system'} for #{transaction.reference_number}")
    transaction.confirm_payment!
  end

  # Bulk check for pending transactions
  def self.check_all_pending
    Transaction.pending.where('created_at > ?', 1.hour.ago).find_each do |transaction|
      service = new(transaction)
      service.check_payment_status
    end
  end
end