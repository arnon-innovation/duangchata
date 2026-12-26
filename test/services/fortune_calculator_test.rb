require "test_helper"

class FortuneCalculatorTest < ActiveSupport::TestCase
  setup { @calculator = FortuneCalculator.new(members(:web)) }

  test "saves the core reading under the start of its period" do
    date = Date.new(2026, 12, 23) # a Wednesday

    { daily: date, weekly: Date.new(2026, 12, 21), monthly: Date.new(2026, 12, 1) }.each do |type, reading_date|
      reading = @calculator.public_send("#{type}_fortune", date)

      assert_equal [ type.to_s, reading_date ], [ reading.reading_type, reading.reading_date ]
      assert_equal OunrakFate.public_send(type, birth_date: members(:web).birth_date, on: date).as_json, JSON.parse(reading.result)
    end
  end

  test "asking again returns the saved reading" do
    date = Date.new(2026, 12, 23)

    assert_equal @calculator.weekly_fortune(date), @calculator.weekly_fortune(date + 1)
  end

  test "needs a completed profile" do
    members(:web).update!(birth_place: nil)

    assert_no_difference "FortuneReading.count" do
      assert_nil @calculator.daily_fortune
    end
  end
end
