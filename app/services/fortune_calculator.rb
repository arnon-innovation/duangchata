# Saves each member's reading once per day, week or month.
# The readings themselves come from the ounrak_fate-core gem.
class FortuneCalculator
  def initialize(member)
    @member = member
  end

  def daily_fortune(date = Date.current)
    find_or_create("daily", date, date)
  end

  def weekly_fortune(date = Date.current)
    find_or_create("weekly", date, date.beginning_of_week)
  end

  def monthly_fortune(date = Date.current)
    find_or_create("monthly", date, date.beginning_of_month)
  end

  private

  def find_or_create(type, date, reading_date)
    return nil unless @member.completed_profile?

    FortuneReading.find_or_create_by(member: @member, reading_date: reading_date, reading_type: type) do |reading|
      reading.result = OunrakFate.public_send(type, birth_date: @member.birth_date, on: date).to_json
    end
  end
end
