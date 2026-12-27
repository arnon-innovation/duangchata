require_relative "birth"
require_relative "zodiac"

module OunrakFate
  # A Western natal chart: tropical zodiac, seen from the centre of the Earth.
  class Western
    NAMES = {
      sun: "อาทิตย์", moon: "จันทร์", mercury: "พุธ", venus: "ศุกร์", mars: "อังคาร", jupiter: "พฤหัสบดี",
      saturn: "เสาร์", uranus: "ยูเรนัส", neptune: "เนปจูน", pluto: "พลูโต", chiron: "ไครอน", true_node: "ราหู (โหนดเหนือ)"
    }.freeze
    HOUSE_SYSTEMS = %i[placidus porphyry equal whole_sign].freeze
    MODALITIES = %w[แม่ธาตุ สถิรธาตุ อุภัยธาตุ].freeze

    # Sign numbers, 0 is Aries. The opposite signs are detriment and fall.
    RULES = {
      sun: [ 4 ], moon: [ 3 ], mercury: [ 2, 5 ], venus: [ 1, 6 ], mars: [ 0, 7 ], jupiter: [ 8, 11 ],
      saturn: [ 9, 10 ], uranus: [ 10 ], neptune: [ 11 ], pluto: [ 7 ]
    }.freeze
    EXALTED = { sun: 0, moon: 1, mercury: 5, venus: 11, mars: 9, jupiter: 3, saturn: 6 }.freeze

    # Angle => [ name, widest gap that still counts ].
    ASPECTS = {
      0 => [ "กุม", 8 ], 60 => [ "โยค", 5 ], 90 => [ "ฉาก", 7 ], 120 => [ "ตรีโกณ", 7 ], 150 => [ "ควินคันซ์", 2 ], 180 => [ "เล็ง", 8 ]
    }.freeze
    PHASES = [
      "จันทร์ดับ", "ข้างขึ้นเสี้ยว", "ขึ้นครึ่งดวง", "ข้างขึ้นค่อนดวง", "จันทร์เพ็ญ", "ข้างแรมค่อนดวง", "แรมครึ่งดวง", "ข้างแรมเสี้ยว"
    ].freeze

    def initialize(birth, house_system: :placidus)
      birth.require_place!
      raise ArgumentError, "house_system must be one of #{HOUSE_SYSTEMS.join(', ')}" unless HOUSE_SYSTEMS.include?(house_system)

      @birth = birth
      @house_system = house_system
    end

    def to_h
      {
        ascendant: Zodiac.place(ascendant),
        midheaven: Zodiac.place(midheaven),
        house_system: @house_system,
        houses: houses.map { |cusp| Zodiac.place(cusp) },
        planets: planets,
        part_of_fortune: placed(part_of_fortune),
        aspects: aspects,
        balance: balance,
        moon_phase: PHASES[((longitudes[:moon] - longitudes[:sun] + 22.5) % 360 / 45).floor]
      }
    end

    def longitudes
      @longitudes ||= NAMES.keys.to_h { |body| [ body, Astronomy.longitude(body, @birth.julian_day) ] }
    end

    def ascendant
      @ascendant ||= Astronomy.ascendant(@birth.julian_day, @birth.latitude, @birth.longitude)
    end

    def midheaven
      @midheaven ||= Astronomy.midheaven(@birth.julian_day, @birth.longitude)
    end

    # The twelve house cusps, first house first.
    def houses
      @houses ||= case @house_system
      when :whole_sign then Array.new(12) { |n| (Zodiac.index(ascendant) + n) % 12 * 30.0 }
      when :equal then Array.new(12) { |n| (ascendant + 30 * n) % 360 }
      when :porphyry then quadrants(*porphyry)
      when :placidus then quadrants(*placidus)
      end
    end

    private

    def planets
      longitudes.to_h do |body, longitude|
        [ body, placed(longitude).merge(name: NAMES[body], retrograde: speeds[body].negative?, dignity: dignity(body, longitude)) ]
      end
    end

    def placed(longitude)
      Zodiac.place(longitude).merge(house: house_of(longitude))
    end

    def house_of(longitude)
      (0..11).find { |n| (longitude - houses[n]) % 360 < (houses[(n + 1) % 12] - houses[n]) % 360 } + 1
    end

    def speeds
      @speeds ||= NAMES.keys.to_h { |body| [ body, Astronomy.speed(body, @birth.julian_day) ] }
    end

    def dignity(body, longitude)
      sign = Zodiac.index(longitude)
      opposite = (sign + 6) % 12
      if RULES.fetch(body, []).include?(sign) then "เกษตร"
      elsif EXALTED[body] == sign then "อุจจ์"
      elsif RULES.fetch(body, []).include?(opposite) then "ประ"
      elsif EXALTED[body] == opposite then "นิจ"
      end
    end

    # By day the Sun is above the horizon, in houses 7 to 12.
    def part_of_fortune
      arc = longitudes[:moon] - longitudes[:sun]
      day = (longitudes[:sun] - ascendant) % 360 >= 180
      (ascendant + (day ? arc : -arc)) % 360
    end

    def aspects
      longitudes.keys.combination(2).filter_map do |first, second|
        gap = Astronomy.difference(longitudes[second], longitudes[first])
        angle, (name, _) = ASPECTS.find { |exact, (_, widest)| (gap.abs - exact).abs <= widest }
        next unless angle

        closing = (speeds[second] - speeds[first]) * (gap.negative? ? -1 : 1) * (gap.abs - angle)
        { between: [ first, second ], angle: angle, name: name, orb: (gap.abs - angle).abs.round(2), applying: closing.negative? }
      end.sort_by { |aspect| aspect[:orb] }
    end

    # How the ten planets are spread over the elements and modalities.
    def balance
      signs = (longitudes.keys - %i[chiron true_node]).map { |body| Zodiac.index(longitudes[body]) }
      {
        elements: Zodiac::ELEMENTS.each_with_index.to_h { |name, n| [ name, signs.count { |sign| sign % 4 == n } ] },
        modalities: MODALITIES.each_with_index.to_h { |name, n| [ name, signs.count { |sign| sign % 3 == n } ] }
      }
    end

    # Cusps 11, 12, 2 and 3; the rest are the angles and the points opposite.
    def quadrants(eleventh, twelfth, second, third)
      first_half = [ ascendant, second, third, midheaven + 180, eleventh + 180, twelfth + 180 ]
      (first_half + first_half.map { |cusp| cusp + 180 }).map { |cusp| cusp % 360 }
    end

    def porphyry
      upper = (ascendant - midheaven) % 360 / 3
      lower = 60 - upper
      [ midheaven + upper, midheaven + 2 * upper, ascendant + lower, ascendant + 2 * lower ]
    end

    # Each cusp has covered a third or two thirds of its own path between horizon and meridian.
    def placidus
      if @birth.latitude.abs > 66
        raise ArgumentError, "Placidus houses do not exist near the poles; use house_system: :whole_sign"
      end

      angle = Astronomy.local_sidereal_angle(@birth.julian_day, @birth.longitude)
      tilt = Astronomy.true_obliquity(@birth.julian_day)
      [ [ 30, 1 / 3r ], [ 60, 2 / 3r ], [ 120, 2 / 3r ], [ 150, 1 / 3r ] ].map do |offset, share|
        cusp = on_ecliptic(angle + offset, tilt)
        50.times do
          declination = Astronomy.asin(Astronomy.sin(tilt) * Astronomy.sin(cusp))
          extra = Astronomy.asin(Astronomy.tan(@birth.latitude) * Astronomy.tan(declination))
          previous = cusp
          cusp = on_ecliptic(angle + offset + share * extra, tilt)
          break if Astronomy.difference(cusp, previous).abs < 1e-9
        end
        cusp
      end
    end

    def on_ecliptic(right_ascension, tilt)
      Astronomy.atan2(Astronomy.sin(right_ascension), Astronomy.cos(right_ascension) * Astronomy.cos(tilt)) % 360
    end
  end
end
