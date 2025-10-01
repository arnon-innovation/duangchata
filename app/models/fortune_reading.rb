class FortuneReading < ApplicationRecord
  belongs_to :member

  READING_TYPES = %w[daily weekly monthly yearly compatibility].freeze

  validates :reading_date, presence: true
  validates :reading_type, presence: true, inclusion: { in: READING_TYPES }
  validates :result, presence: true

  scope :recent, -> { order(reading_date: :desc, created_at: :desc) }
  scope :by_type, ->(type) { where(reading_type: type) }
  scope :for_date, ->(date) { where(reading_date: date) }

  def self.reading_type_name(type)
    {
      "daily" => "รายวัน",
      "weekly" => "รายสัปดาห์",
      "monthly" => "รายเดือน",
      "yearly" => "รายปี",
      "compatibility" => "ดูดวงคู่"
    }[type] || type
  end
end
