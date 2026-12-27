class FortuneReading < ApplicationRecord
  belongs_to :member

  TYPE_NAMES = { "daily" => "รายวัน", "weekly" => "รายสัปดาห์", "monthly" => "รายเดือน" }.freeze

  validates :reading_date, presence: true
  validates :reading_type, presence: true, inclusion: { in: TYPE_NAMES.keys }
  validates :result, presence: true

  scope :recent, -> { order(reading_date: :desc, created_at: :desc) }

  def self.reading_type_name(type)
    TYPE_NAMES.fetch(type, type)
  end
end
