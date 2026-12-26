require "date"
require_relative "core/version"
require_relative "fortune"
require_relative "prompt_pay"

module OunrakFate
  # Readings change at midnight in Thailand, whatever the server's time zone.
  THAI_UTC_OFFSET = "+07:00"

  class << self
    def daily(birth_date:, on: today)
      Fortune.new(birth_date).daily(on)
    end

    def weekly(birth_date:, on: today)
      Fortune.new(birth_date).weekly(on)
    end

    def monthly(birth_date:, on: today)
      Fortune.new(birth_date).monthly(on)
    end

    def today(now = Time.now)
      now.getlocal(THAI_UTC_OFFSET).to_date
    end
  end
end
