require_relative "moment"

module OunrakFate
  module Chinese
    # Four Pillars (八字): year, month, day and hour of birth as stem and branch pairs.
    class BaZi
      GENDERS = %i[male female].freeze
      PILLARS = %i[year month day hour].freeze

      # How another stem relates to the day stem: elements ahead of it => [ same polarity, other polarity ].
      TEN_GODS = [
        [ "比肩 (เพื่อน)", "劫財 (คู่แข่ง)" ], [ "食神 (ผลงาน)", "傷官 (พรสวรรค์)" ], [ "偏財 (ลาภลอย)", "正財 (ทรัพย์หลัก)" ],
        [ "七殺 (แรงกดดัน)", "正官 (ตำแหน่ง)" ], [ "偏印 (ความรู้เฉพาะทาง)", "正印 (ผู้อุปถัมภ์)" ]
      ].freeze

      NOBLEMAN = [ [ 1, 7 ], [ 0, 8 ], [ 11, 9 ], [ 11, 9 ], [ 1, 7 ], [ 0, 8 ], [ 1, 7 ], [ 6, 2 ], [ 5, 3 ], [ 5, 3 ] ].freeze
      SCHOLAR = [ 5, 6, 8, 9, 8, 9, 11, 0, 2, 3 ].freeze

      def initialize(birth, gender: nil, **options)
        raise ArgumentError, "gender must be :male or :female" unless gender.nil? || GENDERS.include?(gender)

        @birth = birth
        @gender = gender
        @moment = Moment.new(birth, **options)
      end

      def to_h
        {
          pillars: pillars.to_h { |name, pillar| [ name, pillar.to_h.merge(gods(name, pillar)) ] },
          day_master: { stem: STEMS[pillars[:day].stem], element: ELEMENTS[pillars[:day].stem_element], yin_yang: pillars[:day].yang? ? "หยาง" : "หยิน" },
          elements: elements,
          stars: stars,
          empty_branches: empty_branches.map { |branch| BRANCHES[branch] },
          animal: animal,
          luck: @gender && luck
        }
      end

      def pillars
        @pillars ||= { year: year_pillar, month: month_pillar, day: @moment.day_pillar, hour: @moment.hour_pillar }
      end

      # Ten-year periods. Three days to the next (or previous) month boundary count as one year.
      def luck(count: 8)
        forward = pillars[:year].yang? == (@gender == :male)
        boundary = month_boundary(forward)
        months = (boundary - @birth.julian_day).abs * 4
        starts_at = ((@birth.time.to_datetime >> months.floor) + months % 1 * 30).to_date
        {
          direction: forward ? :forward : :backward,
          start_age: { years: months.floor / 12, months: months.floor % 12, days: ((months % 1) * 30).floor },
          starts_on: starts_at,
          periods: Array.new(count) do |n|
            pillar = pillars[:month] + (forward ? n + 1 : -n - 1)
            pillar.to_h.merge(god: god(pillar.stem), from_age: (months / 12 + 10 * n).round(1), from_year: starts_at.year + 10 * n)
          end
        }
      end

      private

      def sun
        @sun ||= Astronomy.longitude(:sun, @birth.julian_day)
      end

      # Months run from one 節 to the next: 0 is 寅, from the Sun at 315 degrees.
      def month_number
        ((sun - 315) % 360 / 30).floor
      end

      # The year begins at 立春, not at the lunar new year.
      def year_pillar
        utc = @birth.time.getutc
        year = utc.month <= 3 && month_number >= 9 ? utc.year - 1 : utc.year
        Pillar.new(year - 4)
      end

      def month_pillar
        first_stem = year_pillar.stem % 5 * 2 + 2
        Pillar.from(stem: (first_stem + month_number) % 10, branch: (month_number + 2) % 12)
      end

      def month_boundary(forward)
        start = 315 + 30 * month_number
        target = forward ? start + 30 : start
        travelled = Astronomy.normalize(forward ? target - sun : sun - target)
        Astronomy.sun_at(target % 360, @birth.julian_day + (forward ? travelled : -travelled) / 0.9856)
      end

      def god(stem)
        own = pillars[:day].stem
        TEN_GODS[(stem / 2 - own / 2) % 5][(stem - own).abs % 2]
      end

      def gods(name, pillar)
        {
          god: name == :day ? nil : god(pillar.stem),
          hidden: pillar.hidden.map { |stem| { stem: STEMS[stem], element: ELEMENTS[stem / 2], god: god(stem) } }
        }
      end

      # How many of the eight characters belong to each element.
      def elements
        found = pillars.values.flat_map { |pillar| [ pillar.stem_element, pillar.branch_element ] }.tally
        ELEMENTS.each_with_index.to_h { |name, index| [ name, found.fetch(index, 0) ] }
      end

      # The two branches missing from the ten-day week of the day pillar.
      def empty_branches
        first = (pillars[:day].branch - pillars[:day].stem) % 12
        [ (first + 10) % 12, (first + 11) % 12 ]
      end

      # Symbolic stars, each with the pillars it falls on. The last three count from the day branch.
      def stars
        stem = pillars[:day].stem
        group = pillars[:day].branch % 4
        {
          "天乙貴人 (ผู้อุปถัมภ์)" => NOBLEMAN[stem],
          "文昌 (การศึกษา)" => [ SCHOLAR[stem] ],
          "桃花 (เสน่ห์)" => [ [ 9, 6, 3, 0 ][group] ],
          "驛馬 (การเดินทาง)" => [ [ 2, 11, 8, 5 ][group] ],
          "華蓋 (ศิลปะและจิตวิญญาณ)" => [ [ 4, 1, 10, 7 ][group] ]
        }.transform_values { |branches| PILLARS.select { |name| branches.include?(pillars[name].branch) } }
      end

      def animal
        branch = pillars[:year].branch
        {
          sign: ANIMALS[branch],
          best_match: ANIMALS[(1 - branch) % 12],
          good_matches: [ ANIMALS[(branch + 4) % 12], ANIMALS[(branch + 8) % 12] ],
          clash: ANIMALS[(branch + 6) % 12]
        }
      end
    end
  end
end
