require_relative "calendar"

module OunrakFate
  class Thai
    # Everything Thai astrology reads from the day of birth. The day runs from 06:00 to 06:00.
    class BirthDay
      WEEKDAYS = %w[อาทิตย์ จันทร์ อังคาร พุธ พฤหัสบดี ศุกร์ เสาร์].freeze
      ANIMALS = %w[ชวด ฉลู ขาล เถาะ มะโรง มะเส็ง มะเมีย มะแม วอก ระกา จอ กุน].freeze

      # The planets in the order of the ทักษา wheel, with the years each one rules.
      WHEEL = { sun: 6, moon: 15, mars: 8, mercury: 17, saturn: 10, jupiter: 19, rahu: 12, venus: 21 }.freeze
      CYCLE = WHEEL.values.sum
      DAY_PLANETS = %i[sun moon mars mercury jupiter venus saturn].freeze
      ROLES = %w[บริวาร อายุ เดช ศรี มูละ อุตสาหะ มนตรี กาลกิณี].freeze
      LETTERS = {
        sun: "สระทั้งหมด", moon: "ก ข ค ฆ ง", mars: "จ ฉ ช ซ ฌ ญ", mercury: "ฎ ฏ ฐ ฑ ฒ ณ",
        saturn: "ด ต ถ ท ธ น", jupiter: "บ ป ผ ฝ พ ฟ ภ ม", rahu: "ย ร ล ว", venus: "ศ ษ ส ห ฬ ฮ"
      }.freeze

      # The seven places of each base of เลข 7 ตัว.
      BASES = {
        day: %w[อัตตะ หินะ ธนัง ปิตา มาตา โภคา มัชฌิมา], month: %w[ตนุ กดุมภะ สหัสชะ พันธุ ปุตตะ อริ ปัตนิ],
        year: %w[มรณะ ศุภะ กรรมะ ลาภะ พยายะ ทาสา ทาสี]
      }.freeze

      def initialize(time)
        @time = time
        @date = Date.new(time.year, time.month, time.day)
        @date -= 1 if time.hour < 6
      end

      attr_reader :date

      def to_h
        {
          weekday: weekday, lunar_date: lunar&.to_s, animal: animal && ANIMALS[animal],
          planet: planet, wheel: wheel, periods: periods, seven_numbers: seven_numbers
        }
      end

      def weekday
        name = WEEKDAYS[date.wday]
        planet == :rahu ? "#{name}กลางคืน" : name
      end

      # The planet of the day. Wednesday night, from 18:00, belongs to Rahu.
      def planet
        night = @time.hour >= 18 || @time.hour < 6
        date.wednesday? && night ? :rahu : DAY_PLANETS[date.wday]
      end

      def lunar
        @lunar ||= Calendar.lunar_date(date)
      end

      # The animal year begins on the first waxing day of the fifth lunar month. 0 is ชวด.
      def animal
        lunar && (lunar.year - (lunar.month < 5 ? 1 : 0) - 4) % 12
      end

      # ทักษา: what each planet stands for in this life, and the letters it owns.
      def wheel
        ROLES.zip(order).map { |role, name| { role: role, planet: name, letters: LETTERS[name] } }
      end

      # เสวยอายุ and แทรก: the planets that rule each part of a 108-year life.
      def periods
        age = 0r
        order.map do |ruler|
          from = age
          parts = order.rotate(order.index(ruler)).map do |inserted|
            start = age
            age += Rational(WHEEL[ruler] * WHEEL[inserted], CYCLE)
            { planet: inserted, from_age: start.to_f.round(2), to_age: age.to_f.round(2) }
          end
          { planet: ruler, from_age: from.to_i, to_age: age.to_i, parts: parts }
        end
      end

      # เลข 7 ตัว 4 ฐาน. nil where the lunar calendar is not known.
      def seven_numbers
        return unless lunar

        rows = { day: date.wday + 1, month: lunar.month, year: animal + 1 }.transform_values do |first|
          Array.new(7) { |step| (first - 1 + step) % 7 + 1 }
        end
        BASES.to_h { |base, places| [ base, places.zip(rows[base]).to_h ] }.merge(sums: rows.values.transpose.map(&:sum))
      end

      private

      def order
        WHEEL.keys.rotate(WHEEL.keys.index(planet))
      end
    end
  end
end
