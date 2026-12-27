require "test_helper"

class TestHumanDesign < Minitest::Test
  BODIES = %i[sun earth moon north_node south_node mercury venus mars jupiter saturn uranus neptune pluto].freeze

  # Gate and line of all 26 positions, personality/design, from the reference charts that
  # free-human-design checks itself against.
  REFERENCE = {
    "1992-12-09 00:35:00 +01:00" => [
      %w[26.1/47.3 45.1/22.3 20.5/63.4 26.5/11.5 45.5/12.5 14.3/64.5 60.5/48.5 56.1/15.2 48.2/6.2 13.1/19.6 54.2/38.5 54.3/54.2 43.6/43.2],
      :manifestor, :emotional, "1/3", :single
    ],
    "1969-03-11 03:00:00 -06:00" => [
      %w[22.4/26.6 47.4/45.6 26.5/48.2 25.3/17.3 46.3/18.3 30.4/11.5 42.6/41.4 9.1/32.1 46.5/18.1 42.4/51.4 46.5/46.6 14.5/14.3 6.2/6.3],
      :projector, :emotional, "4/6", :split
    ],
    "1960-09-12 07:35:00 -07:00" => [
      %w[47.3/45.6 22.3/26.6 35.6/19.1 64.5/47.3 63.5/22.3 46.3/53.1 48.3/45.3 12.3/42.4 11.3/10.2 38.3/54.2 4.5/7.6 28.6/28.5 40.1/59.4],
      :manifesting_generator, :emotional, "3/6", :triple_split
    ],
    # That project gets an emotional authority here because its Moon falls 0.5' short of gate 46.
    "1974-08-02 12:00:00 -06:00" => [
      %w[33.3/24.5 19.3/44.5 41.4/46.1 26.2/26.4 45.2/45.4 62.5/24.3 53.1/36.6 59.4/52.4 63.6/63.1 39.4/15.4 32.4/32.5 9.2/9.4 18.1/18.1],
      :generator, :sacral, "3/5", :split
    ],
    "1970-06-04 04:00:00 +01:00" => [
      %w[35.2/63.4 5.2/64.4 35.3/49.4 37.1/63.1 40.1/64.1 23.1/55.1 39.6/36.3 15.4/3.4 50.1/28.4 2.4/27.4 18.1/18.5 14.5/34.1 6.3/6.4],
      :manifesting_generator, :emotional, "2/4", :split
    ]
  }.freeze

  def test_reference_charts
    REFERENCE.each do |time, (positions, *summary)|
      chart = Duangchata.human_design(time: Time.new(time))
      found = BODIES.map { |body| %i[personality design].map { |side| chart[side][body].values_at(:gate, :line).join(".") }.join("/") }

      assert_equal positions, found, time
      assert_equal summary, chart.values_at(:type, :authority, :profile, :definition), time
    end
  end

  # Cases published by openfate.ai, with the moment of design.
  def test_design_moment_and_channels
    {
      "2000-01-01 12:00:30 +00:00" => [ "1999-10-06 01:49:23", :manifesting_generator, [ [ 10, 34 ], [ 13, 33 ], [ 27, 50 ], [ 30, 41 ] ] ],
      "1992-05-02 12:00:30 -04:00" => [ "1992-02-04 01:44:14", :reflector, [] ],
      "1984-06-15 14:30:30 -04:00" => [ "1984-03-17 05:21:43", :manifestor, [ [ 35, 36 ] ] ],
      "2024-10-27 01:30:30 +01:00" => [ "2024-07-28 16:32:18", :manifestor, [ [ 4, 63 ], [ 35, 36 ] ] ]
    }.each do |time, (design_time, type, channels)|
      chart = Duangchata.human_design(time: Time.new(time))

      assert_in_delta Time.new("#{design_time} UTC").to_f, chart[:design_time].to_f, 10, time
      assert_equal [ type, channels ], chart.values_at(:type, :channels), time
    end
  end

  def test_reflector_has_no_centers
    chart = Duangchata.human_design(time: Time.new("1992-05-02 12:00:30 -04:00"))

    assert_equal [ :lunar, "6/2", :none, [] ], chart.values_at(:authority, :profile, :definition, :defined_centers)
    assert_equal 9, chart[:open_centers].size
  end

  def test_tables_are_complete
    design = Duangchata::HumanDesign

    assert_equal (1..64).to_a, design::WHEEL.sort
    assert_equal (1..64).to_a, design::CENTER_OF.keys.sort
    assert_equal (1..64).to_a, design::CHANNELS.flatten.uniq.sort
    assert_equal [ 36, 64 ], [ design::CHANNELS.uniq.size, design::HEXAGRAMS.uniq.size ]
  end

  def test_gene_keys_use_the_same_positions
    spheres = Duangchata.gene_keys(time: Time.new("1972-08-02 14:30:00 +07:00"))[:spheres]
    expected = {
      life_work: "33.3", evolution: "19.3", radiance: "24.5", purpose: "44.5", attraction: "11.3", iq: "12.6",
      eq: "4.4", sq: "12.3", core: "12.1", culture: "58.5", pearl: "10.2"
    }

    assert_equal expected, spheres.transform_values { |sphere| sphere.values_at(:key, :line).join(".") }
    assert_equal 19, spheres[:life_work][:partner]
  end
end
