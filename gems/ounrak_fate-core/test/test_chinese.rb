require "test_helper"

class TestChinese < Minitest::Test
  Calendar = OunrakFate::Chinese::Calendar
  # New moons within seconds of midnight. The Earth's rotation cannot be predicted that closely.
  TOO_CLOSE = %w[2057-09-28 2097-08-07].freeze

  def test_months_match_the_hong_kong_observatory
    rows = File.readlines("#{__dir__}/data/hko_lunar_months.csv", chomp: true).drop(2).map { |line| line.split(",") }

    assert_operator rows.size, :>, 2400
    rows.each do |date, month|
      next if TOO_CLOSE.include?(date)

      lunar = Calendar.lunar_date(Date.parse(date))

      assert_equal [ month.to_i, 1 ], [ lunar.month, lunar.day ], date
    end
  end

  def test_leap_months
    { "2020-05-23" => [ 2020, 4 ], "2023-03-22" => [ 2023, 2 ], "2033-12-22" => [ 2033, 11 ], "1984-11-23" => [ 1984, 10 ] }.each do |date, expected|
      lunar = Calendar.lunar_date(Date.parse(date))

      assert lunar.leap, date
      assert_equal expected, [ lunar.year, lunar.month ], date
    end
  end

  # Charts from the tests of lunar-javascript, where the day changes at midnight unless it says 23.
  def test_four_pillars
    {
      [ "2005-12-23 08:37", 0 ] => "乙酉 戊子 辛巳 壬辰", [ "1988-02-15 23:30", 0 ] => "戊辰 甲寅 庚子 戊子",
      [ "1988-02-15 23:30", 23 ] => "戊辰 甲寅 辛丑 戊子", [ "1988-02-15 22:30", 0 ] => "戊辰 甲寅 庚子 丁亥",
      [ "1988-02-02 22:30", 0 ] => "丁卯 癸丑 丁亥 辛亥", [ "2020-01-06 11:22", 0 ] => "己亥 丁丑 戊申 戊午",
      [ "1999-06-07 09:11", 0 ] => "己卯 庚午 庚寅 辛巳"
    }.each do |(time, day_starts_at), expected|
      chart = OunrakFate.chinese(time: china(time), day_starts_at: day_starts_at)

      assert_equal expected, chart[:four_pillars][:pillars].values.map { |pillar| pillar[:name] }.join(" "), time
      assert_nil chart[:purple_star]
    end
  end

  def test_ten_year_periods
    forward = OunrakFate.chinese(time: china("2022-03-09 20:51"), gender: :male)[:four_pillars][:luck]
    backward = OunrakFate.chinese(time: china("2018-06-11 09:30"), gender: :female)[:four_pillars][:luck]

    assert_equal [ :forward, Date.new(2030, 12, 12), "甲辰" ], [ forward[:direction], forward[:starts_on], forward[:periods].first[:name] ]
    assert_equal({ years: 8, months: 9, days: 2 }, forward[:start_age])
    assert_equal [ :backward, Date.new(2020, 3, 21), "丁巳" ], [ backward[:direction], backward[:starts_on], backward[:periods].first[:name] ]
  end

  # Charts from the tests of iztro: bureau, life and body palaces, and the masters of both.
  def test_purple_star
    {
      [ "2000-08-16 04:00", :female ] => %w[木三局 午 戌 破軍 文昌], [ "1980-02-14 00:30", :male ] => %w[水二局 丑 丑 巨門 天相],
      [ "1987-09-23 00:30", :female ] => %w[土五局 酉 酉 文曲 天同], [ "2023-04-10 08:00", :female ] => %w[金四局 子 申 貪狼 天同] # leap month
    }.each do |(time, gender), expected|
      chart = purple_star(time, gender)

      assert_equal expected, chart.values_at(:bureau, :life_palace, :body_palace, :life_master, :body_master), time
      assert_equal 14, chart[:palaces].sum { |palace| palace[:major_stars].size }
      assert_equal 14, chart[:palaces].sum { |palace| palace[:minor_stars].size }
      assert_equal 4, chart[:palaces].flat_map { |palace| palace[:major_stars] + palace[:minor_stars] }.count { |star| star[:change] }
    end
  end

  def test_purple_star_palaces
    chart = purple_star("2000-08-16 04:00", :female)
    palaces = chart[:palaces].to_h { |palace| [ palace[:branch], palace ] }

    assert_equal [ "壬", 3..12 ], chart[:palaces].first.values_at(:stem, :ages)
    assert_equal [ "戊", 43..52 ], palaces["寅"].values_at(:stem, :ages)
    assert_equal [ "己", 53..62 ], palaces["丑"].values_at(:stem, :ages)
    assert_empty chart[:palaces].last[:major_stars] # the parents' palace
    assert_equal [ "紫微" ], purple_star("2023-04-10 08:00", :female)[:palaces][6][:major_stars].map { |star| star[:name] }
  end

  def test_true_solar_time_follows_the_sun
    time = china("2000-08-16 13:05") # the Sun over Urumqi is more than two hours behind the clock

    clock = OunrakFate.chinese(time: time)[:four_pillars][:pillars][:hour][:animal]
    sun = OunrakFate.chinese(time: time, latitude: 43.8, longitude: 87.6, true_solar_time: true)[:four_pillars][:pillars][:hour][:animal]

    assert_equal %w[มะแม มะเส็ง], [ clock, sun ]
    assert_raises(ArgumentError) { OunrakFate.chinese(time: time, true_solar_time: true) }
  end

  def test_rejects_bad_options
    assert_raises(ArgumentError) { OunrakFate.chinese(time: china("2000-08-16 04:00"), gender: :other) }
    assert_raises(ArgumentError) { OunrakFate.chinese(time: china("2000-08-16 04:00"), day_starts_at: 6) }
  end

  private

  def china(text) = Time.new("#{text}:00 +08:00")
  def purple_star(time, gender) = OunrakFate.chinese(time: china(time), gender: gender)[:purple_star]
end
