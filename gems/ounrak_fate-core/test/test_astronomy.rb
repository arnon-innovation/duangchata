require "test_helper"

class TestAstronomy < Minitest::Test
  A = OunrakFate::Astronomy
  # Widest gap allowed, in seconds of arc.
  TOLERANCE = Hash.new(3).merge("moon" => 15)

  def test_longitudes_match_nasa_jpl
    rows = File.readlines("#{__dir__}/data/jpl_longitudes.csv", chomp: true).drop(2).map { |line| line.split(",") }

    assert_operator rows.size, :>, 200
    rows.each do |body, day, longitude|
      gap = A.difference(A.longitude(body.to_sym, day.to_f), longitude.to_f).abs * 3600

      assert_operator gap, :<, TOLERANCE[body], "#{body} on #{day}"
    end
  end

  def test_sun_at_finds_the_moment
    spring = A.sun_at(0, A.julian_day(Time.utc(2024, 3, 20)))

    assert_in_delta Time.utc(2024, 3, 20, 3, 6).to_f, A.time_at(spring).to_f, 60 # the published equinox
  end

  def test_julian_day_round_trip
    assert_in_delta 2_451_545.0, A.julian_day(Time.utc(2000, 1, 1, 12)), 1e-9
    assert_in_delta Time.utc(2000, 1, 1, 12).to_f, A.time_at(2_451_545.0).to_f, 0.001
  end

  def test_birth_rejects_bad_input
    [
      { time: "1990-05-01" }, { time: Time.utc(1899, 12, 1) }, { time: Time.utc(2101, 2, 1) },
      { time: Time.utc(2000), latitude: 13.7 }, { time: Time.utc(2000), latitude: 91, longitude: 0 },
      { time: Time.utc(2000), latitude: 0, longitude: 181 }
    ].each { |input| assert_raises(ArgumentError, input.inspect) { OunrakFate::Birth.new(**input) } }
  end
end
