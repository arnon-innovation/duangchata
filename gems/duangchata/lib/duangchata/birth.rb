require_relative "astronomy"

module Duangchata
  # When and where someone was born.
  #
  # `time` must carry the UTC offset that clocks used there on that day, for example
  # Time.new(1990, 5, 1, 8, 30, 0, "+07:00"). Latitude is positive north, longitude positive east.
  class Birth
    attr_reader :time, :latitude, :longitude

    def initialize(time:, latitude: nil, longitude: nil)
      raise ArgumentError, "time must be a Time with a UTC offset" unless time.is_a?(Time)
      raise ArgumentError, "latitude and longitude go together" if latitude.nil? != longitude.nil?
      raise ArgumentError, "latitude must be between -90 and 90" unless latitude.nil? || (-90..90).cover?(latitude)
      raise ArgumentError, "longitude must be between -180 and 180" unless longitude.nil? || (-180..180).cover?(longitude)

      @time = Time.at(time.to_r, in: time.utc_offset)
      unless Astronomy::YEARS.cover?(@time.getutc.year)
        raise ArgumentError, "only births from #{Astronomy::YEARS.min} to #{Astronomy::YEARS.max} are supported"
      end

      @latitude = latitude
      @longitude = longitude
    end

    def julian_day
      @julian_day ||= Astronomy.julian_day(time)
    end

    # Hours after midnight on the local clock.
    def hour
      time.hour + time.min / 60.0 + time.sec / 3600.0
    end

    def require_place!
      raise ArgumentError, "this chart needs latitude and longitude" if latitude.nil?
    end
  end
end
