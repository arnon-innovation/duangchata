class PaymentMailer < ApplicationMailer
  default from: 'noreply@ounrakfate.com'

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

  # แจ้งเตือนเมื่อเครดิตใกล้หมด
  def credit_low(member)
    @member = member
    @credits = member.credits
    @packages = Package.active.order(:position).limit(3)

    mail(
      to: @member.email,
      subject: "⚠️ เครดิตใกล้หมด - เหลือเพียง #{@credits} เครดิต"
    )
  end
end
