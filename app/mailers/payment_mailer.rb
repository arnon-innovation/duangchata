class PaymentMailer < ApplicationMailer
  # ส่งอีเมลเมื่อชำระเงินสำเร็จ
  def payment_success(transaction)
    @transaction = transaction
    @member = transaction.member
    @credits_added = transaction.credits
    @new_total = @member.credits

    mail(
      to: @member.email,
      subject: "✅ ชำระเงินสำเร็จ - ได้รับ #{@credits_added} เครดิต"
    )
  end
end
