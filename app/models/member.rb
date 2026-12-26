class Member < ApplicationRecord
  # A clock time, not a moment: it must read back as entered in any time zone.
  self.skip_time_zone_conversion_for_attributes = [ :birth_time ]

  # Password-based login
  has_secure_password validations: false

  # Associations
  has_many :fortune_readings, dependent: :destroy
  has_many :transactions, dependent: :destroy

  # OmniAuth LINE fields (provider/uid) added via migration
  validates :name, presence: true, length: { maximum: 100 }
  validates :email, allow_blank: true, uniqueness: true, length: { maximum: 255 }, format: { with: /\A[^\s@]+@[^\s@]+\z/ }
  validates :provider, inclusion: { in: %w[line], allow_blank: true }
  validates :uid, presence: true, if: -> { provider.present? }

  # Astrology fields validations
  validates :phone_number, format: { with: /\A0\d{9}\z/, message: "must be a valid Thai phone number (10 digits starting with 0)" }, allow_blank: true
  validates :birth_date, comparison: { less_than_or_equal_to: -> { Date.current } }, allow_blank: true
  validate :birth_time_requires_birth_date

  # For traditional signup ensure password present
  validate :password_presence_for_local

  def self.from_omniauth(auth)
    provider = auth.provider
    uid = auth.uid
    info = auth.info || {}
    name = info.name || info.nickname || "LINE User"
    email = info.email
    image = info.image

    member = find_or_initialize_by(provider:, uid:)
    member.name = name if member.name.blank?
    member.email = email if email.present? && member.email.blank?
    member.line_profile = { image: image, raw_info: auth.extra&.raw_info }.to_json
    member.save!
    member
  end

  def completed_profile?
    birth_date.present? && birth_time.present? && birth_place.present? && phone_number.present?
  end

  def has_credits?(amount = 1)
    credits >= amount
  end

  def deduct_credits!(amount)
    with_lock do
      next false unless has_credits?(amount)

      decrement!(:credits, amount)
      true
    end
  end

  def credit_balance_low?
    credits <= 5
  end

  private

  def password_presence_for_local
    if provider.blank?
      if password_digest.blank? && (password.blank? || password_confirmation.blank?)
        errors.add(:password, "can't be blank")
      end
    end
  end

  def birth_time_requires_birth_date
    if birth_time.present? && birth_date.blank?
      errors.add(:birth_time, "requires birth date to be filled")
    end
  end
end
