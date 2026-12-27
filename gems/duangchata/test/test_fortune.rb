require "test_helper"

class TestFortune < Minitest::Test
  BIRTH_DATE = Date.new(1990, 5, 1) # 0+1+0+5+1+9+9+0 = 25, 2+5 = 7

  def test_daily
    reading = Duangchata.daily(birth_date: BIRTH_DATE, on: Date.new(2026, 12, 27)) # a Sunday

    assert_equal %i[date life_path fortune_number luck_score lucky_color lucky_direction prediction advice], reading.keys
    assert_equal "27/12/2026", reading[:date]
    assert_equal 7, reading[:life_path]
    assert_equal 7, reading[:fortune_number] # (7 + 27) % 9
    assert_equal 70, reading[:luck_score]
    assert_equal "ม่วง", reading[:lucky_color]
    assert_equal "ทิศตะวันตก", reading[:lucky_direction]
  end

  def test_weekly_runs_from_monday_to_sunday_across_new_year
    [ Date.new(2026, 12, 28), Date.new(2027, 1, 1), Date.new(2027, 1, 3) ].each do |date|
      reading = Duangchata.weekly(birth_date: BIRTH_DATE, on: date)

      assert_equal %w[28/12/2026 03/01/2027], reading.values_at(:week_start, :week_end)
      assert_equal 6, reading[:fortune_number] # (7 + week 53) % 9
      assert_equal "ความรับผิดชอบและครอบครัว", reading[:theme]
    end
  end

  def test_monthly
    reading = Duangchata.monthly(birth_date: BIRTH_DATE, on: Date.new(2026, 12, 27))

    assert_equal "December 2026", reading[:month]
    assert_equal 1, reading[:fortune_number] # (7 + 12) % 9
    assert_equal %i[month fortune_number overview career love health finance], reading.keys
  end

  def test_every_number_from_1_to_9_has_text
    numbers = (1..9).map { |day| Duangchata.daily(birth_date: BIRTH_DATE, on: Date.new(2026, 1, day)) }

    assert_equal [ *1..9 ], numbers.map { |reading| reading[:fortune_number] }.sort
    assert(numbers.all? { |reading| reading.values.none?(&:nil?) })
  end

  def test_today_follows_thailand
    midnight_in_bangkok = Time.utc(2026, 12, 26, 17, 0)

    assert_equal Date.new(2026, 12, 27), Duangchata.today(midnight_in_bangkok)
    assert_equal Date.new(2026, 12, 26), Duangchata.today(midnight_in_bangkok - 1)
    assert_includes [ Duangchata.today, Duangchata.today - 1 ].map { |date| date.strftime("%d/%m/%Y") },
      Duangchata.daily(birth_date: BIRTH_DATE)[:date]
  end

  def test_rejects_values_that_are_not_dates
    assert_raises(ArgumentError) { Duangchata.daily(birth_date: nil) }
    assert_raises(ArgumentError) { Duangchata.daily(birth_date: "1990-05-01") }
    assert_raises(ArgumentError) { Duangchata.weekly(birth_date: BIRTH_DATE, on: nil) }
  end

  def test_loads_without_rails
    refute defined?(ActiveSupport)
  end
end
