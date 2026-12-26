class Transaction < ApplicationRecord
  belongs_to :member
  belongs_to :package, optional: true

  # Enums
  enum :status, {
    pending: "pending",
    confirmed: "confirmed",
    expired: "expired",
    cancelled: "cancelled"
  }

  enum :payment_method, {
    promptpay: "promptpay",
    bank_transfer: "bank_transfer"
  }

  # Validations
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :reference_number, presence: true, uniqueness: true
  validates :credits, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, presence: true
  validates :payment_method, presence: true

  # Callbacks
  before_validation :generate_reference_number, on: :create
  before_validation :set_expiry_time, on: :create
  after_update :add_credits_to_member, if: :just_confirmed?
  # Notify only once the credits are committed, so a mail or LINE failure can't roll back a payment.
  after_update_commit :notify_member, if: :just_confirmed?

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :paid, -> { confirmed }
  scope :for_member, ->(member) { where(member: member) }
  scope :expired_pending, -> { where(status: "pending").where("expires_at < ?", Time.current) }

  # Methods
  def formatted_amount
    "฿#{amount.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end

  # Nothing writes the "expired" status when time runs out, so a stale pending row counts as expired too.
  def expired?
    super || (pending? && expires_at.past?)
  end

  # Locks the row: the payment page polls, and two overlapping checks must not add credits twice.
  def confirm_payment!
    with_lock do
      next false if expired? || !pending?

      update!(status: "confirmed", paid_at: Time.current)
    end
  end

  def cancel!
    with_lock do
      next false unless pending?

      update!(status: "cancelled")
    end
  end

  # Seconds left to pay.
  def time_remaining
    return 0 if !pending? || expired?
    (expires_at - Time.current).to_i
  end

  def qr_code_data
    return nil unless promptpay_qr_data.present?
    JSON.parse(promptpay_qr_data)
  rescue JSON::ParserError
    nil
  end

  private

  def generate_reference_number
    self.reference_number ||= "PAY#{Time.current.strftime('%Y%m%d')}#{SecureRandom.hex(6).upcase}"
  end

  def set_expiry_time
    self.expires_at ||= 15.minutes.from_now
  end

  def just_confirmed?
    saved_change_to_status? && confirmed?
  end

  def add_credits_to_member
    member.increment!(:credits, credits)
  end

  def notify_member
    # LINE members often have no email address.
    PaymentMailer.payment_success(self).deliver_later if member.email.present?
    LineNotificationService.new.send_payment_success(member, self)
  end
end
