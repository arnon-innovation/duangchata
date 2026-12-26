class Package < ApplicationRecord
  has_many :transactions, dependent: :nullify

  # Validations
  validates :name, presence: true
  validates :credits, presence: true, numericality: { greater_than: 0 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :position, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_position, -> { order(:position) }

  # Callbacks
  before_validation :set_default_position, on: :create

  # Methods
  def formatted_price
    "฿#{price.to_i.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end

  def credits_per_baht
    return 0 if price.zero?
    (credits.to_f / price).round(2)
  end

  def price_per_credit
    return 0 if credits.zero?
    (price / credits).round(2)
  end

  def bonus_percentage
    return 0 if credits <= price
    ((credits - price).to_f / price * 100).round(0)
  end

  private

  def set_default_position
    self.position ||= (Package.maximum(:position) || 0) + 1
  end
end
