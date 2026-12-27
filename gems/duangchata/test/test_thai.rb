require "test_helper"

class TestThai < Minitest::Test
  Calendar = Duangchata::Thai::Calendar
  BANGKOK = { latitude: 13.75, longitude: 100.5 }.freeze

  # มาฆบูชา, วิสาขบูชา and ลอยกระทง all fall on the fifteenth waxing day.
  def test_festival_dates
    {
      "2002-02-26" => 4, "2004-03-05" => 4, "2005-02-23" => 3, "2005-05-22" => 6, "2008-05-19" => 6, "2008-11-12" => 12,
      "2013-02-25" => 3, "2013-05-24" => 6, "2013-11-17" => 12, "2020-05-06" => 6, "2020-10-31" => 12,
      "2023-03-06" => 4, "2023-06-03" => 7, "2023-11-27" => 12, "2026-05-31" => 7, "2026-11-24" => 12
    }.each do |date, month|
      lunar = Calendar.lunar_date(Date.parse(date))

      assert_equal [ month, :waxing, 15 ], [ lunar.month, lunar.phase, lunar.day ], date
    end
  end

  def test_months_stay_with_the_moon
    Calendar::YEARS.each do |year|
      day = Calendar.year_start(year)
      Calendar.months(year).each do |number, _, length|
        new_moon = (Duangchata::Astronomy.new_moon(day.jd) + 0.5 + 7 / 24.0).floor

        assert_includes(-1..2, day.jd - new_moon, "month #{number} of #{year}")
        day += length
      end
    end
  end

  def test_unknown_years_have_no_lunar_date
    birth_day = chart(Time.new(1905, 6, 1, 12, 0, 0, "+07:00"))[:birth_day]

    assert_nil birth_day[:lunar_date]
    assert_nil birth_day[:animal]
    assert_nil birth_day[:seven_numbers]
    assert_equal "พฤหัสบดี", birth_day[:weekday]
    assert_nil Calendar.lunar_date(Date.new(2101, 3, 1))
  end

  def test_day_begins_at_six
    assert_equal %w[อังคาร พุธ พุธ พุธกลางคืน พุธกลางคืน พฤหัสบดี], [ [ 2, 5 ], [ 2, 6 ], [ 2, 17 ], [ 2, 18 ], [ 3, 5 ], [ 3, 6 ] ].map { |day, hour|
      chart(Time.new(1987, 12, day, hour, 0, 0, "+07:00"))[:birth_day][:weekday]
    }
  end

  # Letters to avoid in a name, by day of birth, as Thairath lists them.
  def test_wheel
    { 28 => "ศ ษ ส ห ฬ ฮ", 29 => "สระทั้งหมด", 27 => "ฎ ฏ ฐ ฑ ฒ ณ" }.each do |day, letters|
      wheel = chart(Time.new(2026, 6, day, 12, 0, 0, "+07:00"))[:birth_day][:wheel]

      assert_equal [ "กาลกิณี", letters ], wheel.last.values_at(:role, :letters), day
    end
  end

  def test_periods_cover_108_years
    periods = chart(Time.new(2026, 6, 28, 12, 0, 0, "+07:00"))[:birth_day][:periods]

    assert_equal [ 0, 6, 21, 29, 46, 56, 75, 87 ], periods.map { |period| period[:from_age] }
    assert_equal 108, periods.last[:to_age]
    assert_in_delta 0.83, periods.first[:parts][1].then { |part| part[:to_age] - part[:from_age] }, 0.011 # Moon in the Sun's period
  end

  # Worked examples: weekday, lunar month, animal and the sums of the three bases.
  def test_seven_numbers
    [ [ 4, 9, "ขาล", [ 10, 13, 16, 12, 15, 11, 7 ] ], [ 0, 2, "ขาล", [ 6, 9, 12, 15, 18, 14, 10 ] ], [ 4, 9, "กุน", [ 12, 15, 18, 7, 10, 13, 9 ] ] ].each do |wday, month, animal, sums|
      day = (Date.new(1980, 1, 1)..Date.new(2030, 1, 1)).lazy.select { |date| date.wday == wday }
        .map { |date| Duangchata::Thai::BirthDay.new(Time.new(date.year, date.month, date.day, 12)) }
        .find { |birth_day| birth_day.lunar.month == month && birth_day.to_h[:animal] == animal }

      assert_equal sums, day.seven_numbers[:sums]
    end
  end

  def test_ayanamsa_is_lahiri
    assert_in_delta 23.85709, Duangchata::Thai.ayanamsa(2_451_545.0), 0.0005 # Swiss Ephemeris, J2000
  end

  def test_chart
    chart = chart(Time.new(1987, 12, 2, 12, 0, 0, "+07:00"), **BANGKOK)

    assert_equal 12, chart[:houses].size
    assert_equal chart[:lagna][:sign], chart[:houses].first[:sign]
    assert_equal chart[:planets].size, chart[:houses].sum { |house| house[:planets].size }
    assert_equal [ "มีน", [ "เกษตร" ] ], chart[:planets][:jupiter].values_at(:sign, :standards)
  end

  # Lords of the nine and three parts of each sign, from Aries, as printed in
  # คัมภีร์โหราศาสตร์ไทยมาตรฐานฉบับสมบูรณ์ (Thai Wikisource).
  NINTHS = %w[๓๖๔๒๑๔๖๓๕ ๗๗๕๓๖๔๒๑๔ ๖๓๕๗๗๕๓๖๔ ๒๑๔๖๓๕๗๗๕].freeze
  THIRDS = %w[๓๑๕ ๖๔๗ ๔๖๗ ๒๓๕ ๑๕๓ ๔๗๖ ๖๗๔ ๓๕๒ ๕๓๑ ๗๖๔ ๗๔๖ ๕๒๓].freeze

  def test_parts_of_a_sign_match_the_textbook
    12.times do |sign|
      assert_equal NINTHS[sign % 4], lords(sign, 9, :navamsa), "ninths of sign #{sign}"
      assert_equal THIRDS[sign], lords(sign, 3, :triyamsa), "thirds of sign #{sign}"
    end
  end

  # The textbook gives Saturn only Capricorn, and Aquarius to Rahu.
  def test_saturn_has_no_standard_in_aquarius_or_leo
    {
      [ 1993, 7, 1 ] => [ "กุมภ์", [] ], [ 2006, 12, 1 ] => [ "สิงห์", [] ],
      [ 1991, 7, 1 ] => [ "มังกร", [ "เกษตร" ] ], [ 2005, 7, 1 ] => [ "กรกฎ", [ "ประ" ] ]
    }.each do |day, expected|
      assert_equal expected, chart(Time.new(*day, 12, 0, 0, "+07:00"))[:planets][:saturn].values_at(:sign, :standards), day
    end
  end

  def test_rahu_still_rules_the_house_of_aquarius
    house = chart(Time.new(1987, 12, 2, 12, 0, 0, "+07:00"), **BANGKOK)[:houses].find { |found| found[:sign] == "กุมภ์" }

    assert_equal :rahu, house[:lord]
  end

  def test_place_is_optional
    chart = chart(Time.new(1987, 12, 2, 12, 0, 0, "+07:00"))

    assert_nil chart[:lagna]
    assert_nil chart[:houses]
    assert_equal "พิจิก", chart[:planets][:sun][:sign]
  end

  # A chart of 18 September 1923 in a Thai textbook has Ketu in Aries.
  def test_ketu
    assert_equal "เมษ", chart(Time.new(1923, 9, 18, 8, 0, 0, "+07:00"))[:planets][:ketu][:sign]
  end

  private

  def chart(time, **place) = Duangchata.thai(time: time, **place)

  # Read in the middle of each part.
  def lords(sign, count, kind)
    Array.new(count) { |n| Duangchata::Thai.parts(sign * 30 + (n + 0.5) * 30 / count)[kind][:lord] }
      .map { |lord| Duangchata::Thai::PLANETS[lord].first }.join
  end
end
