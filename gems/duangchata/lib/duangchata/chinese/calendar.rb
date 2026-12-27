require "date"
require_relative "../astronomy"

module Duangchata
  module Chinese
    # The Chinese lunar calendar, worked out from new moons and solar terms seen at Beijing
    # time. Rules as in the national standard GB/T 33661-2017.
    module Calendar
      LunarDate = Struct.new(:year, :month, :day, :leap, keyword_init: true)

      # The 24 solar terms from the Sun at 315 degrees, 15 degrees apart.
      TERMS = %w[立春 雨水 驚蟄 春分 清明 穀雨 立夏 小滿 芒種 夏至 小暑 大暑 立秋 處暑 白露 秋分 寒露 霜降 立冬 小雪 大雪 冬至 小寒 大寒].freeze
      BEIJING = 8 / 24.0
      # From 1914 to 1928 almanacs used Beijing's own local time, 116 degrees 25 minutes east.
      LOCAL_TIME = (116 + 25 / 60.0) / 360
      LOCAL_TIME_YEARS = (2_420_133.5...2_425_612.5)

      module_function

      def lunar_date(date)
        year = date.year
        year += 1 if date.jd >= eleventh_month(year)
        month, first_day, leap = months(year).reverse.find { |_, start, _| start <= date.jd }
        LunarDate.new(year: month >= 11 ? year - 1 : year, month: month, day: date.jd - first_day + 1, leap: leap)
      end

      # The months between two winter solstices: [ number, Julian Day Number of day 1, leap? ].
      def months(year)
        @months ||= {}
        @months[year] ||= begin
          first = eleventh_month(year - 1)
          last = eleventh_month(year)
          starts = [ first ]
          starts << new_moon_day(starts.last + 30) while starts.last < last
          # Thirteen months: the first one without a principal term repeats the number before it.
          leap = starts.size == 14 ? starts.each_cons(2).find_index { |from, to| principal_term(from) == principal_term(to) } : nil
          number = 10
          starts[...-1].each_with_index.map do |start, index|
            number += 1 unless index == leap
            [ (number - 1) % 12 + 1, start, index == leap ]
          end
        end.freeze
      end

      # The moment of a solar term in a Gregorian year. 0 is 立春, 21 is 冬至, 22 is 小寒.
      def term_at(index, year)
        day = index >= 22 ? 5 + (index - 22) * 15 : 35 + index * 15.22
        Astronomy.sun_at((315 + 15 * index) % 360, Date.new(year, 1, 1).jd + day)
      end

      # The first day of the month that holds the winter solstice.
      def eleventh_month(year)
        @eleventh_months ||= {}
        @eleventh_months[year] ||= begin
          solstice = day_number(term_at(21, year))
          start = new_moon_day(solstice)
          start = new_moon_day(solstice - 20) if start > solstice
          following = new_moon_day(start + 30)
          following <= solstice ? following : start
        end
      end

      def new_moon_day(near)
        day_number(Astronomy.new_moon(near))
      end

      # How many principal terms the Sun has passed when a day begins.
      def principal_term(day)
        (Astronomy.longitude(:sun, day - 0.5 - offset(day)) / 30).floor
      end

      # The Julian Day Number of the Beijing calendar day a moment falls on.
      def day_number(moment)
        (moment + 0.5 + offset(moment)).floor
      end

      def offset(moment)
        LOCAL_TIME_YEARS.cover?(moment) ? LOCAL_TIME : BEIJING
      end
    end
  end
end
