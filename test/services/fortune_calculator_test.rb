require "test_helper"

class FortuneCalculatorTest < ActiveSupport::TestCase
  DATE = Date.new(2026, 12, 23) # a Wednesday

  setup do
    @member = members(:web)
    @calculator = FortuneCalculator.new(@member)
  end

  test "charges for a new reading and saves it under the start of its period" do
    { "daily" => [ 1, DATE ], "weekly" => [ 2, Date.new(2026, 12, 21) ], "monthly" => [ 3, Date.new(2026, 12, 1) ] }.each do |type, (cost, reading_date)|
      reading, charged = nil
      assert_difference -> { @member.reload.credits }, -cost do
        reading, charged = @calculator.open(type, DATE)
      end

      assert_equal [ cost, type, reading_date ], [ charged, reading.reading_type, reading.reading_date ]
      assert_equal Duangchata.public_send(type, birth_date: @member.birth_date, on: DATE).as_json, JSON.parse(reading.result)
    end
  end

  test "a saved reading is free for the rest of its period" do
    first, = @calculator.open("weekly", DATE)
    @member.update!(credits: 0)

    assert_equal [ first, 0 ], @calculator.open("weekly", Date.new(2026, 12, 27))
    assert_nil @calculator.open("weekly", Date.new(2026, 12, 28))
  end

  test "saves nothing when there are not enough credits" do
    @member.update!(credits: 2)

    assert_no_difference -> { FortuneReading.count } do
      assert_nil @calculator.open("monthly", DATE)
    end
    assert_equal 2, @member.reload.credits
  end

  test "gives the credits back when the reading cannot be made" do
    @member.update_columns(birth_date: nil)

    assert_raises(ArgumentError) { @calculator.open("daily", DATE) }
    assert_equal 10, @member.reload.credits
  end

  test "rejects unknown types" do
    assert_raises(KeyError) { @calculator.open("yearly", DATE) }
  end
end
