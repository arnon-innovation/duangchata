require "test_helper"

class TestWestern < Minitest::Test
  # Diana, Princess of Wales: the chart astrotheme.com publishes has the ascendant at 18°24 Sagittarius.
  DIANA = { time: Time.new(1961, 7, 1, 19, 45, 0, "+01:00"), latitude: 52.8333, longitude: 0.5 }.freeze

  def test_published_chart
    chart = Duangchata.western(**DIANA)

    assert_equal [ "ธนู", 18, 24 ], chart[:ascendant].values_at(:sign, :degree, :minute)
    assert_equal "กรกฎ", chart[:planets][:sun][:sign]
    assert_equal "กุมภ์", chart[:planets][:moon][:sign]
    assert_equal 7, chart[:planets][:sun][:house]
    assert chart[:planets][:mercury][:retrograde]
    assert_equal 12, chart[:houses].size
  end

  def test_opposite_houses_face_each_other
    %i[placidus porphyry equal whole_sign].each do |system|
      cusps = Duangchata.western(**DIANA, house_system: system)[:houses].map { |house| house[:longitude] }

      6.times { |n| assert_in_delta 180, (cusps[n + 6] - cusps[n]) % 360, 0.001, "#{system} house #{n + 1}" }
    end
  end

  def test_placidus_stops_near_the_poles
    far_north = { time: DIANA[:time], latitude: 70, longitude: 20 }

    assert_raises(ArgumentError) { Duangchata.western(**far_north) }
    assert Duangchata.western(**far_north, house_system: :whole_sign)
    assert_raises(ArgumentError) { Duangchata.western(**DIANA, house_system: :koch) }
  end
end
