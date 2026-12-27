require "date"

module OunrakFate
  class Thai
    # The Thai lunar calendar from 1914 to 2100.
    #
    # Extra months and days are announced, not calculated: the published rules disagree with the
    # calendar in many years. So the years are listed, as in the calendar tables of the
    # python-holidays project. Future years are that table's forecast.
    module Calendar
      EXTRA_MONTH = [
        1915, 1918, 1920, 1923, 1926, 1928, 1931, 1934, 1937, 1939, 1942, 1944, 1947, 1950,
        1953, 1956, 1958, 1961, 1964, 1966, 1969, 1972, 1975, 1977, 1980, 1983, 1985, 1988,
        1991, 1993, 1996, 1999, 2002, 2004, 2007, 2010, 2012, 2015, 2018, 2021, 2023, 2026,
        2029, 2031, 2034, 2037, 2040, 2043, 2045, 2048, 2050, 2053, 2056, 2059, 2062, 2064,
        2066, 2069, 2072, 2074, 2077, 2080, 2082, 2085, 2088, 2091, 2094, 2096, 2099
      ].freeze
      EXTRA_DAY = [
        1914, 1917, 1925, 1929, 1933, 1936, 1945, 1949, 1952, 1957, 1963, 1970, 1973, 1979,
        1987, 1990, 1997, 2000, 2005, 2009, 2016, 2020, 2025, 2032, 2035, 2041, 2046, 2052,
        2055, 2058, 2067, 2071, 2076, 2083, 2086, 2092, 2097
      ].freeze

      YEARS = (1914..2100)
      # Month 1, waxing day 1, of the lunar year that covers most of 1914.
      FIRST_DAY = Date.new(1913, 11, 28)

      # second is true in the repeated eighth month. phase is :waxing up to day 15, then :waning from day 1.
      LunarDate = Data.define(:year, :month, :second, :phase, :day) do
        def to_s
          "#{phase == :waxing ? 'ขึ้น' : 'แรม'} #{day} ค่ำ เดือน #{month}#{' หลัง' if second}"
        end
      end

      class << self
        # nil outside the listed years.
        def lunar_date(date)
          year = date.year + 1
          year -= 1 while YEARS.cover?(year) && year_start(year) > date
          year -= 1 if year > YEARS.end
          return unless YEARS.cover?(year) && date < year_start(year) + months(year).sum(&:last)

          left = (date - year_start(year)).to_i
          month, second, = months(year).find do |_, _, length|
            next true if left < length

            left -= length
            false
          end
          LunarDate.new(year: year, month: month, second: second, phase: left < 15 ? :waxing : :waning, day: left % 15 + 1)
        end

        # Each month as [ number, repeated, days ].
        def months(year)
          (1..12).flat_map do |number|
            length = number.even? || (number == 7 && EXTRA_DAY.include?(year)) ? 30 : 29
            month = [ [ number, false, length ] ]
            month << [ 8, true, 30 ] if number == 8 && EXTRA_MONTH.include?(year)
            month
          end
        end

        def year_start(year)
          starts.fetch(year - YEARS.begin)
        end

        private

        def starts
          @starts ||= YEARS.each_with_object([ FIRST_DAY ]) { |year, days| days << days.last + months(year).sum(&:last) }.freeze
        end
      end
    end
  end
end
