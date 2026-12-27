require_relative "birth"
require_relative "zodiac"
require_relative "thai/birth_day"

module OunrakFate
  # A Thai chart: the sidereal zodiac with the Lahiri ayanamsa, twelve houses counted by sign
  # from the lagna, and the readings that start from the day of birth.
  class Thai
    # Lahiri, without nutation, on 21 March 1956.
    AYANAMSA = 23.245524743
    AYANAMSA_DAY = 2_435_553.5

    # Thai numeral of each planet. มฤตยู is Uranus.
    PLANETS = {
      sun: [ "๑", "อาทิตย์" ], moon: [ "๒", "จันทร์" ], mars: [ "๓", "อังคาร" ], mercury: [ "๔", "พุธ" ], jupiter: [ "๕", "พฤหัสบดี" ],
      venus: [ "๖", "ศุกร์" ], saturn: [ "๗", "เสาร์" ], rahu: [ "๘", "ราหู" ], ketu: [ "๙", "เกตุ" ], uranus: [ "๐", "มฤตยู" ]
    }.freeze

    HOUSES = %w[ตนุ กดุมภะ สหัชชะ พันธุ ปุตตะ อริ ปัตนิ มรณะ ศุภะ กัมมะ ลาภะ วินาศ].freeze
    LORDS = %i[mars venus mercury moon sun mercury venus mars jupiter saturn rahu jupiter].freeze
    # Rahu rules Aquarius as a house, but its ninths and thirds stay with Saturn.
    PART_LORDS = LORDS.map { |lord| lord == :rahu ? :saturn : lord }.freeze

    # Signs where a planet has a standard, 0 for Aries. ประ and นิจ are opposite เกษตร and อุจจ์.
    HOME = { sun: [ 4 ], moon: [ 3 ], mars: [ 0, 7 ], mercury: [ 2, 5 ], jupiter: [ 8, 11 ], venus: [ 1, 6 ], saturn: [ 9 ], rahu: [ 10 ] }.freeze
    EXALTED = { sun: 0, moon: 1, mars: 9, mercury: 5, jupiter: 3, venus: 11, saturn: 6, rahu: 7 }.freeze
    GREAT_WHEEL = { sun: 3, moon: 0, mars: 5, mercury: 4, jupiter: 7, venus: 8, saturn: 1, rahu: 9 }.freeze
    ROYAL_LUCK = { sun: 2, moon: 5, mars: 1, mercury: 4, jupiter: 0, venus: 3, saturn: 7, rahu: 6 }.freeze

    MANSIONS = %w[
      อัศวินี ภรณี กฤติกา โรหิณี มฤคศิระ อารทรา ปุนัพสุ ปุษยะ อาศเลษา มาฆะ บุรพผลคุนี อุตรผลคุนี หัสตะ จิตรา
      สวาติ วิสาขะ อนุราธะ เชษฐา มูละ บุรพาษาฒ อุตราษาฒ ศรวณะ ธนิษฐา ศตภิษัช บุรพภัทรบท อุตรภัทรบท เรวดี
    ].freeze
    MANSION_GROUPS = %w[ทลิทโท มหัทธโน โจโร ภูมิปาโล เทศาตรี เทวี เพชฌฆาต ราชา สมโณ].freeze

    # Thai Ketu is not the south node. It goes backwards round the zodiac in 679 days.
    KETU_PERIOD = 679
    KETU_START = 1_954_167 + 345

    def self.ayanamsa(jd)
      AYANAMSA + Astronomy.precession(jd) - Astronomy.precession(AYANAMSA_DAY)
    end

    # นวางศ์ is a ninth of a sign and ตรียางศ์ a third, each with the lord of the sign it stands for.
    def self.parts(longitude)
      ninth = (longitude * 0.3).floor % 12
      third = (Zodiac.index(longitude) + (longitude % 30 / 10).floor * 4) % 12
      { navamsa: ninth, triyamsa: third }.transform_values { |sign| { sign: Zodiac::SIGNS[sign], lord: PART_LORDS[sign] } }
    end

    def initialize(birth)
      @birth = birth
      @jd = birth.julian_day
    end

    # lagna and house are nil when the birthplace is not known.
    def to_h
      {
        ayanamsa: self.class.ayanamsa(@jd).round(4),
        lagna: lagna && describe(lagna),
        houses: houses,
        planets: planets,
        moon_mansion: moon_mansion,
        lunar_day: (Astronomy.normalize(longitudes[:moon] - longitudes[:sun]) / 12).floor + 1,
        birth_day: BirthDay.new(@birth.time).to_h
      }
    end

    def planets
      longitudes.to_h do |name, longitude|
        sign = Zodiac.index(longitude)
        [ name, { number: PLANETS[name].first, name: PLANETS[name].last, **describe(longitude), house: house(sign), standards: standards(name, sign) } ]
      end
    end

    private

    def longitudes
      @longitudes ||= PLANETS.keys.to_h do |name|
        longitude = case name
        when :rahu then sidereal(Astronomy.longitude(:mean_node, @jd))
        when :ketu then ketu
        else sidereal(Astronomy.longitude(name, @jd))
        end
        [ name, longitude ]
      end
    end

    def lagna
      return unless @birth.latitude && @birth.longitude

      @lagna ||= sidereal(Astronomy.ascendant(@jd, @birth.latitude, @birth.longitude))
    end

    # The ayanamsa has no nutation in it, so it comes off the longitude as well.
    def sidereal(longitude)
      Astronomy.normalize(longitude - Astronomy.nutation_in_longitude(@jd) - self.class.ayanamsa(@jd))
    end

    # Counted in days of Thai time.
    def ketu
      days = @jd + 0.5 + 7 / 24.0 - KETU_START
      Astronomy.normalize(-days % KETU_PERIOD * 360.0 / KETU_PERIOD)
    end

    def describe(longitude)
      Zodiac.place(longitude).merge(self.class.parts(longitude))
    end

    def house(sign)
      lagna && HOUSES[(sign - Zodiac.index(lagna)) % 12]
    end

    def houses
      return unless lagna

      first = Zodiac.index(lagna)
      HOUSES.each_with_index.map do |name, index|
        sign = (first + index) % 12
        { name: name, sign: Zodiac::SIGNS[sign], lord: LORDS[sign], planets: longitudes.select { |_, longitude| Zodiac.index(longitude) == sign }.keys }
      end
    end

    def standards(planet, sign)
      return [] unless HOME.key?(planet)

      opposite = (sign + 6) % 12
      {
        "เกษตร" => HOME[planet].include?(sign), "ประ" => HOME[planet].include?(opposite),
        "อุจจ์" => EXALTED[planet] == sign, "นิจ" => EXALTED[planet] == opposite,
        "มหาจักร" => GREAT_WHEEL[planet] == sign, "จุลจักร" => GREAT_WHEEL[planet] == opposite,
        "ราชาโชค" => ROYAL_LUCK[planet] == sign, "เทวีโชค" => ROYAL_LUCK[planet] == opposite
      }.select { |_, found| found }.keys
    end

    def moon_mansion
      position = longitudes[:moon] * 27 / 360
      index = position.floor
      { number: index + 1, name: MANSIONS[index], part: (position % 1 * 4).floor + 1, group: MANSION_GROUPS[index % 9] }
    end
  end
end
