require_relative "astronomy/tables"

module Duangchata
  # Where the Sun, Moon and planets are in the sky, seen from the centre of the Earth.
  #
  # Moments are Julian Days in Universal Time. Longitudes are degrees along the ecliptic from
  # the true equinox of date, which is what almanacs and tropical charts use. The formulas
  # follow Meeus, "Astronomical Algorithms" (2nd ed.); README.md lists how closely they match
  # NASA JPL.
  module Astronomy
    BODIES = %i[sun moon mercury venus mars jupiter saturn uranus neptune pluto chiron mean_node true_node].freeze
    YEARS = (1900..2100)

    J2000 = 2_451_545.0
    DEGREES = 180 / Math::PI
    RADIANS = Math::PI / 180
    ARCSECONDS = Math::PI / 648_000
    LIGHT_DAYS_PER_AU = 0.0057755183
    SYNODIC_MONTH = 29.530588861

    # The Moon's longitude: [ 0.000001 degree, multiples of D, M, M', F ]. Meeus, table 47.A.
    MOON = [
      [ 6288774, 0, 0, 1, 0 ], [ 1274027, 2, 0, -1, 0 ], [ 658314, 2, 0, 0, 0 ], [ 213618, 0, 0, 2, 0 ],
      [ -185116, 0, 1, 0, 0 ], [ -114332, 0, 0, 0, 2 ], [ 58793, 2, 0, -2, 0 ], [ 57066, 2, -1, -1, 0 ],
      [ 53322, 2, 0, 1, 0 ], [ 45758, 2, -1, 0, 0 ], [ -40923, 0, 1, -1, 0 ], [ -34720, 1, 0, 0, 0 ],
      [ -30383, 0, 1, 1, 0 ], [ 15327, 2, 0, 0, -2 ], [ -12528, 0, 0, 1, 2 ], [ 10980, 0, 0, 1, -2 ],
      [ 10675, 4, 0, -1, 0 ], [ 10034, 0, 0, 3, 0 ], [ 8548, 4, 0, -2, 0 ], [ -7888, 2, 1, -1, 0 ],
      [ -6766, 2, 1, 0, 0 ], [ -5163, 1, 0, -1, 0 ], [ 4987, 1, 1, 0, 0 ], [ 4036, 2, -1, 1, 0 ],
      [ 3994, 2, 0, 2, 0 ], [ 3861, 4, 0, 0, 0 ], [ 3665, 2, 0, -3, 0 ], [ -2689, 0, 1, -2, 0 ],
      [ -2602, 2, 0, -1, 2 ], [ 2390, 2, -1, -2, 0 ], [ -2348, 1, 0, 1, 0 ], [ 2236, 2, -2, 0, 0 ],
      [ -2120, 0, 1, 2, 0 ], [ -2069, 0, 2, 0, 0 ], [ 2048, 2, -2, -1, 0 ], [ -1773, 2, 0, 1, -2 ],
      [ -1595, 2, 0, 0, 2 ], [ 1215, 4, -1, -1, 0 ], [ -1110, 0, 0, 2, 2 ], [ -892, 3, 0, -1, 0 ],
      [ -810, 2, 1, 1, 0 ], [ 759, 4, -1, -2, 0 ], [ -713, 0, 2, -1, 0 ], [ -700, 2, 2, -1, 0 ],
      [ 691, 2, 1, -2, 0 ], [ 596, 2, -1, 0, -2 ], [ 549, 4, 0, 1, 0 ], [ 537, 0, 0, 4, 0 ],
      [ 520, 4, -1, 0, 0 ], [ -487, 1, 0, -2, 0 ], [ -399, 2, 1, 0, -2 ], [ -381, 0, 0, 2, -2 ],
      [ 351, 1, 1, 1, 0 ], [ -340, 3, 0, -2, 0 ], [ 330, 4, 0, -3, 0 ], [ 327, 2, -1, 2, 0 ],
      [ -323, 0, 2, 1, 0 ], [ 299, 1, 1, -1, 0 ], [ 294, 2, 0, 3, 0 ]
    ].freeze

    # The largest terms of nutation: [ longitude, obliquity in 0.0001", multiples of D, M, M', F, node ].
    NUTATION = [
      [ -171996, 92025, 0, 0, 0, 0, 1 ], [ -13187, 5736, -2, 0, 0, 2, 2 ], [ -2274, 977, 0, 0, 0, 2, 2 ],
      [ 2062, -895, 0, 0, 0, 0, 2 ], [ 1426, 54, 0, 1, 0, 0, 0 ], [ 712, -7, 0, 0, 1, 0, 0 ],
      [ -517, 224, -2, 1, 0, 2, 2 ], [ -386, 200, 0, 0, 0, 2, 1 ], [ -301, 129, 0, 0, 1, 2, 2 ],
      [ 217, -95, -2, -1, 0, 2, 2 ], [ -158, 0, -2, 0, 1, 0, 0 ], [ 129, -70, -2, 0, 0, 2, 1 ],
      [ 123, -53, 0, 0, -1, 2, 2 ]
    ].freeze

    # Seconds between the steady time planets keep and clock time, every five years from 1895.
    # Measured to 2025, then held: nobody can predict it to better than a few seconds.
    DELTA_T = [ -6.5, -2.8, 3.9, 10.5, 17.2, 21.2, 23.6, 24.0, 23.9, 24.3, 26.8, 29.1, 31.1, 33.2, 35.7,
                40.2, 45.5, 50.5, 54.3, 56.9, 60.8, 63.8, 64.7, 66.1, 67.6, 69.4, 69.1 ].freeze

    module_function

    def julian_day(time)
      (time.to_r / 86_400 + Rational(4_881_175, 2)).to_f
    end

    def time_at(julian_day)
      Time.at(((julian_day - 2_440_587.5) * 86_400).round, in: "UTC")
    end

    def longitude(body, jd)
      t = centuries(jd)
      case body
      when :sun then planet(:sun, t)
      when :moon then normalize(moon(t) + nutation(t).first)
      when :mean_node then normalize(mean_node(t) + nutation(t).first)
      when :true_node then normalize(mean_node(t) + node_swing(t) + nutation(t).first)
      when *BODIES then planet(body, t)
      else raise ArgumentError, "unknown body: #{body.inspect}"
      end
    end

    # Degrees a day. Negative while the body moves backwards.
    def speed(body, jd)
      difference(longitude(body, jd + 0.05), longitude(body, jd - 0.05)) / 0.1
    end

    # The moment nearest to `near` when the Sun stands at `target` degrees.
    def sun_at(target, near)
      8.times do
        step = difference(target, longitude(:sun, near)) / 0.98564736
        near += step
        break if step.abs < 1e-7
      end
      near
    end

    # The new moon nearest to `near`.
    def new_moon(near)
      10.times do
        step = -difference(longitude(:moon, near), longitude(:sun, near)) * SYNODIC_MONTH / 360
        near += step
        break if step.abs < 1e-6
      end
      near
    end

    def true_obliquity(jd)
      t = centuries(jd)
      mean_obliquity(t) + nutation(t).last
    end

    # The part of the ecliptic crossing the meridian, in degrees of right ascension.
    def local_sidereal_angle(jd, east_longitude)
      t = (jd - J2000) / 36_525
      greenwich = 280.46061837 + 360.98564736629 * (jd - J2000) + 0.000387933 * t**2 - t**3 / 38_710_000
      normalize(greenwich + nutation(centuries(jd)).first * cos(true_obliquity(jd)) + east_longitude)
    end

    # The degree rising on the eastern horizon.
    def ascendant(jd, latitude, east_longitude)
      ascendant_at(local_sidereal_angle(jd, east_longitude), latitude, true_obliquity(jd))
    end

    def ascendant_at(sidereal_angle, latitude, obliquity)
      normalize(atan2(cos(sidereal_angle), -(sin(sidereal_angle) * cos(obliquity) + tan(latitude) * sin(obliquity))))
    end

    # The degree crossing the meridian above.
    def midheaven(jd, east_longitude)
      angle = local_sidereal_angle(jd, east_longitude)
      normalize(atan2(sin(angle), cos(angle) * cos(true_obliquity(jd))))
    end

    # Degrees the equinox has moved since J2000.
    def precession(jd)
      t = centuries(jd)
      (5029.0966 * t + 1.11113 * t**2) / 3600
    end

    def nutation_in_longitude(jd)
      nutation(centuries(jd)).first
    end

    def normalize(degrees)
      degrees % 360
    end

    # The short way round from `from` to `to`, between -180 and 180.
    def difference(to, from)
      (to - from + 180) % 360 - 180
    end

    def delta_t(jd)
      position = ((jd - J2000) / 365.25 + 105) / 5
      index = position.floor.clamp(0, DELTA_T.size - 1)
      following = DELTA_T[index + 1] || DELTA_T[index]
      DELTA_T[index] + (following - DELTA_T[index]) * (position - index)
    end

    def centuries(jd)
      (jd + delta_t(jd) / 86_400 - J2000) / 36_525
    end

    def planet(body, t)
      distance = 1.0
      apparent = nil
      # Light takes time to arrive: look at where both ends were when it left.
      3.times do
        then_t = t - distance * LIGHT_DAYS_PER_AU / 36_525
        earth = rectangular(*vsop87(:earth, then_t))
        point = body == :sun ? [ 0.0, 0.0, 0.0 ] : heliocentric(body, then_t)
        x, y, z = point.zip(earth).map { |a, b| a - b }
        distance = Math.sqrt(x * x + y * y + z * z)
        apparent = Math.atan2(y, x) * DEGREES
      end
      # The last term moves VSOP87's equinox to the standard one.
      normalize(apparent + nutation(t).first - 0.09033 / 3600)
    end

    def heliocentric(body, t)
      return rectangular(*vsop87(body, t)) if Tables::VSOP87.key?(body)

      to_date(chebyshev(body, t), t)
    end

    def vsop87(body, t)
      tau = t / 10
      Tables::VSOP87.fetch(body).map do |powers|
        powers.reverse.reduce(0.0) do |total, terms|
          total * tau + terms.sum { |amplitude, phase, frequency| amplitude * Math.cos(phase + frequency * tau) }
        end
      end
    end

    def rectangular(longitude, latitude, distance)
      flat = distance * Math.cos(latitude)
      [ flat * Math.cos(longitude), flat * Math.sin(longitude), distance * Math.sin(latitude) ]
    end

    def chebyshev(body, t)
      table = Tables::CHEBYSHEV.fetch(body)
      position = (t * 36_525 + J2000 - table[:start]) / table[:days]
      index = position.floor.clamp(0, table[:segments].size - 1)
      x = 2 * (position - index) - 1
      table[:segments][index].map do |coefficients|
        last = before = 0.0
        coefficients.drop(1).reverse_each { |c| last, before = c + 2 * x * last - before, last }
        coefficients.first + x * last - before
      end
    end

    # From the ecliptic of J2000 to the ecliptic of date. Meeus, chapter 21.
    def to_date(point, t)
      x, y, z = point
      eta = (47.0029 * t - 0.03302 * t**2) * ARCSECONDS
      node = 174.876384 * RADIANS - (869.8089 * t - 0.03536 * t**2) * ARCSECONDS
      along = x * Math.cos(node) + y * Math.sin(node)
      across = x * Math.sin(node) - y * Math.cos(node)
      turned = Math.cos(eta) * across - Math.sin(eta) * z
      angle = node + (5029.0966 * t + 1.11113 * t**2) * ARCSECONDS
      [
        along * Math.cos(angle) + turned * Math.sin(angle),
        along * Math.sin(angle) - turned * Math.cos(angle),
        Math.cos(eta) * z + Math.sin(eta) * across
      ]
    end

    # The Moon's longitude before nutation.
    def moon(t)
      arguments = moon_arguments(t)
      mean = 218.3164477 + 481_267.88123421 * t - 0.0015786 * t**2 + t**3 / 538_841
      # The Earth's orbit is becoming rounder, which weakens the terms with the Sun's anomaly.
      eccentricity = 1 - 0.002516 * t - 0.0000074 * t**2
      total = MOON.sum do |amplitude, *multiples|
        amplitude * eccentricity**multiples[1].abs * sin(combine(multiples, arguments))
      end
      total += 3958 * sin(119.75 + 131.849 * t) + 1962 * sin(mean - arguments[3]) + 318 * sin(53.09 + 479_264.29 * t)
      mean + total / 1e6
    end

    def moon_arguments(t)
      [
        297.8501921 + 445_267.1114034 * t - 0.0018819 * t**2,
        357.5291092 + 35_999.0502909 * t - 0.0001536 * t**2,
        134.9633964 + 477_198.8675055 * t + 0.0087414 * t**2,
        93.2720950 + 483_202.0175233 * t - 0.0036539 * t**2,
        mean_node(t)
      ]
    end

    def mean_node(t)
      125.0445479 - 1934.1362891 * t + 0.0020754 * t**2
    end

    # How far the true node is from the mean one.
    def node_swing(t)
      arguments = moon_arguments(t)
      Tables::NODE.sum { |amplitude, *multiples| amplitude * sin(combine(multiples, arguments)) }
    end

    # Nutation in longitude and obliquity, in degrees.
    def nutation(t)
      arguments = moon_arguments(t)
      NUTATION.each_with_object([ 0.0, 0.0 ]) do |(longitude, obliquity, *multiples), total|
        angle = combine(multiples, arguments)
        total[0] += longitude * sin(angle) / 36_000_000
        total[1] += obliquity * cos(angle) / 36_000_000
      end
    end

    def mean_obliquity(t)
      23.43929111 - (46.8150 * t + 0.00059 * t**2 - 0.001813 * t**3) / 3600
    end

    def combine(multiples, arguments)
      multiples.each_with_index.sum { |multiple, index| multiple * arguments[index] }
    end

    def sin(degrees) = Math.sin(degrees * RADIANS)
    def cos(degrees) = Math.cos(degrees * RADIANS)
    def tan(degrees) = Math.tan(degrees * RADIANS)
    def asin(value) = Math.asin(value) * DEGREES
    def atan2(y, x) = Math.atan2(y, x) * DEGREES

    private_class_method :planet, :heliocentric, :vsop87, :rectangular, :chebyshev, :to_date, :moon,
                         :moon_arguments, :mean_node, :node_swing, :nutation, :mean_obliquity, :combine, :centuries
  end
end
