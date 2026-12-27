# Tells LINE members about their payments. Members who signed up by email are skipped.
class LineNotificationService
  def send_payment_success(member, transaction)
    push(member) { LineMessages.payment_success(member, transaction) }
  end

  def send_payment_pending(member, transaction)
    push(member) { LineMessages.payment_pending(transaction) }
  end

  private

  def push(member)
    return unless member.provider == "line" && member.uid.present?

    LineMessaging.push(member.uid, yield)
  end
end
