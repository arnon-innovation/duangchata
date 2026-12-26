# Opens a member's reading, charging credits the first time in each day, week or month.
# The readings themselves come from the ounrak_fate-core gem.
class FortuneCalculator
  COSTS = { "daily" => 1, "weekly" => 2, "monthly" => 3 }.freeze

  def initialize(member)
    @member = member
  end

  # Returns [ reading, credits charged ], or nil if the member cannot afford it.
  # Locks the member, so overlapping requests cannot pay twice or overspend.
  # An error undoes the charge along with the reading.
  def open(type, date = Date.current)
    cost = COSTS.fetch(type)
    key = { reading_type: type, reading_date: period_start(type, date) }

    @member.with_lock do
      saved = @member.fortune_readings.find_by(key)
      next [ saved, 0 ] if saved
      next unless @member.deduct_credits!(cost)

      result = OunrakFate.public_send(type, birth_date: @member.birth_date, on: date)
      [ @member.fortune_readings.create!(**key, result: result.to_json), cost ]
    end
  end

  private

  def period_start(type, date)
    case type
    when "daily" then date
    when "weekly" then date.beginning_of_week
    when "monthly" then date.beginning_of_month
    end
  end
end
