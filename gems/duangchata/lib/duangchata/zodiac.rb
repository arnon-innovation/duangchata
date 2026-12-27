module Duangchata
  # What Western and Thai charts share: the twelve signs, the planets' names and their dignities.
  module Zodiac
    SIGNS = %w[เมษ พฤษภ เมถุน กรกฎ สิงห์ กันย์ ตุล พิจิก ธนู มังกร กุมภ์ มีน].freeze
    ELEMENTS = %w[ไฟ ดิน ลม น้ำ].freeze

    module_function

    def index(longitude)
      (longitude % 360 / 30).floor
    end

    # 95.5 => { sign: "กรกฎ", degree: 5, minute: 30, longitude: 95.5 }
    def place(longitude)
      minutes = (longitude % 30 * 60).floor
      { sign: SIGNS[index(longitude)], degree: minutes / 60, minute: minutes % 60, longitude: longitude.round(4) }
    end
  end
end
