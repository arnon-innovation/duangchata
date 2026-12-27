require_relative "../birth"
require_relative "calendar"
require_relative "pillar"

module OunrakFate
  module Chinese
    # The Chinese date and hour of a birth, by the clock where the person was born.
    class Moment
      DAY_STARTS = [ 23, 0 ].freeze

      attr_reader :birth

      # day_starts_at: 23 gives the hour before midnight to the next day, as older texts do;
      # 0 changes the day at midnight. Schools disagree. true_solar_time: read the hour from the
      # Sun over the birthplace, not from the clock.
      def initialize(birth, day_starts_at: 23, true_solar_time: false)
        raise ArgumentError, "day_starts_at must be 23 or 0" unless DAY_STARTS.include?(day_starts_at)

        birth.require_place! if true_solar_time
        @birth = birth
        @day_starts_at = day_starts_at
        @clock = true_solar_time ? sundial : birth.time
      end

      # The date the day pillar and the lunar date belong to.
      def date
        date = Date.new(@clock.year, @clock.month, @clock.day)
        @day_starts_at == 23 && @clock.hour == 23 ? date + 1 : date
      end

      # 0 is 子, from 23:00 to 00:59.
      def hour_branch
        (@clock.hour + 1) / 2 % 12
      end

      def lunar
        @lunar ||= Calendar.lunar_date(date)
      end

      def day_pillar
        Pillar.new(date.jd + 49)
      end

      def hour_pillar
        # Late 子 always takes its stem from the coming day.
        day = @clock.hour == 23 && @day_starts_at.zero? ? day_pillar + 1 : day_pillar
        Pillar.from(stem: (day.stem % 5 * 2 + hour_branch) % 10, branch: hour_branch)
      end

      private

      # Clock time, corrected for longitude and for the Sun running fast or slow.
      def sundial
        jd = birth.julian_day
        sun = Astronomy.longitude(:sun, jd)
        right_ascension = Astronomy.atan2(Astronomy.sin(sun) * Astronomy.cos(Astronomy.true_obliquity(jd)), Astronomy.cos(sun))
        # The Sun crosses the meridian when the sidereal angle equals its right ascension.
        hour_angle = (Astronomy.local_sidereal_angle(jd, birth.longitude) - right_ascension) % 360
        clock_angle = (birth.hour * 15 + 180) % 360
        birth.time + (Astronomy.difference(hour_angle, clock_angle) * 240).round
      end
    end
  end
end
