require "date"
require_relative "duangchata/version"
require_relative "duangchata/fortune"
require_relative "duangchata/prompt_pay"
require_relative "duangchata/western"
require_relative "duangchata/chinese"
require_relative "duangchata/thai"
require_relative "duangchata/human_design"
require_relative "duangchata/gene_keys"

module Duangchata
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

    # Birth charts. `time` is the clock time at the birthplace with its UTC offset on that day.
    def western(time:, latitude:, longitude:, **options)
      Western.new(Birth.new(time: time, latitude: latitude, longitude: longitude), **options).to_h
    end

    def thai(time:, latitude: nil, longitude: nil)
      Thai.new(Birth.new(time: time, latitude: latitude, longitude: longitude)).to_h
    end

    # Purple Star and the ten-year periods depend on gender, so they are nil without it.
    def chinese(time:, gender: nil, latitude: nil, longitude: nil, **options)
      birth = Birth.new(time: time, latitude: latitude, longitude: longitude)
      {
        four_pillars: Chinese::BaZi.new(birth, gender: gender, **options).to_h,
        purple_star: gender && Chinese::ZiWei.new(birth, gender: gender, **options).to_h
      }
    end

    def human_design(time:)
      HumanDesign.new(Birth.new(time: time)).to_h
    end

    def gene_keys(time:)
      GeneKeys.new(Birth.new(time: time)).to_h
    end

    def today(now = Time.now)
      now.getlocal(THAI_UTC_OFFSET).to_date
    end
  end
end
