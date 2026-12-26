module PaymentsHelper
  # Thai label and colour name for a transaction's status.
  def payment_status_badge(transaction)
    # Checked first: a pending transaction whose time has run out is still stored as "pending".
    return [ "หมดอายุ", "gray" ] if transaction.expired?

    case transaction.status
    when "confirmed" then [ "ชำระแล้ว", "green" ]
    when "pending" then [ "รอชำระเงิน", "yellow" ]
    when "cancelled" then [ "ยกเลิก", "red" ]
    end
  end
end
