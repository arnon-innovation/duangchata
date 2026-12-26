# Preview all emails at http://localhost:3000/rails/mailers/payment_mailer
class PaymentMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/payment_mailer/payment_success
  def payment_success
    PaymentMailer.payment_success(Transaction.last)
  end

  # Preview this email at http://localhost:3000/rails/mailers/payment_mailer/credit_low
  def credit_low
    PaymentMailer.credit_low(Member.last)
  end
end
