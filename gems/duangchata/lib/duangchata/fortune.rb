module Duangchata
  # Numerology reading for one birth date. Returns plain hashes and stores nothing.
  class Fortune
    LUCKY_COLORS = {
      1 => "แดง",
      2 => "ส้ม",
      3 => "เหลือง",
      4 => "เขียว",
      5 => "ฟ้า",
      6 => "น้ำเงิน",
      7 => "ม่วง",
      8 => "ชมพู",
      9 => "ทอง"
    }.freeze

    LUCKY_DIRECTIONS = {
      1 => "ทิศเหนือ",
      2 => "ทิศตะวันออกเฉียงเหนือ",
      3 => "ทิศตะวันออก",
      4 => "ทิศตะวันออกเฉียงใต้",
      5 => "ทิศใต้",
      6 => "ทิศตะวันตกเฉียงใต้",
      7 => "ทิศตะวันตก",
      8 => "ทิศตะวันตกเฉียงเหนือ",
      9 => "ตรงกลาง"
    }.freeze

    DAILY_PREDICTIONS = {
      1 => "วันนี้เป็นวันที่ดีสำหรับการเริ่มต้นสิ่งใหม่ๆ พลังงานของคุณอยู่ในช่วงสูงสุด",
      2 => "วันนี้เหมาะกับการทำงานร่วมกับผู้อื่น ความสัมพันธ์จะราบรื่น",
      3 => "ความคิดสร้างสรรค์ของคุณไหลลื่น เหมาะกับงานที่ต้องใช้จินตนาการ",
      4 => "วันนี้ควรมุ่งเน้นความมั่นคงและการวางแผนระยะยาว",
      5 => "การเปลี่ยนแปลงอาจเกิดขึ้น ยอมรับและปรับตัวให้ทันกับสถานการณ์",
      6 => "ความรับผิดชอบและความสัมพันธ์ในครอบครัวเป็นสิ่งสำคัญวันนี้",
      7 => "วันนี้เหมาะกับการค้นหาความรู้ใหม่และการพัฒนาตนเอง",
      8 => "โชคลาภด้านการเงินและความสำเร็จในงานอาชีพมาเยือน",
      9 => "ความเมตตาและการให้เป็นสิ่งที่จะนำพาความสุขมาสู่คุณ"
    }.freeze

    DAILY_ADVICE = {
      1 => "กล้าตัดสินใจและเชื่อมั่นในตัวเอง",
      2 => "รับฟังความคิดเห็นของผู้อื่นและทำงานเป็นทีม",
      3 => "แสดงออกอย่างสร้างสรรค์และสนุกกับสิ่งที่ทำ",
      4 => "มีวินัยและมุ่งมั่นกับเป้าหมาย",
      5 => "เปิดใจรับสิ่งใหม่และยืดหยุ่น",
      6 => "ดูแลคนที่คุณรักและรับผิดชอบต่อหน้าที่",
      7 => "ใช้เวลาในการคิดทบทวนและเรียนรู้",
      8 => "มุ่งมั่นทำงานและจัดการการเงินอย่างชาญฉลาด",
      9 => "มอบความช่วยเหลือและแบ่งปันความรู้"
    }.freeze

    WEEKLY_THEMES = {
      1 => "การเริ่มต้นและความเป็นผู้นำ",
      2 => "ความสัมพันธ์และความร่วมมือ",
      3 => "ความคิดสร้างสรรค์และการสื่อสาร",
      4 => "ความมั่นคงและการทำงานหนัก",
      5 => "การเปลี่ยนแปลงและการผจญภัย",
      6 => "ความรับผิดชอบและครอบครัว",
      7 => "การเรียนรู้และปัญญา",
      8 => "ความสำเร็จและความมั่งคั่ง",
      9 => "ความเมตตาและการให้"
    }.freeze

    # Not personal yet: every reading of the same type gets this text.
    WEEKLY_TEXT = {
      opportunities: "โอกาสในการพัฒนาตนเองและบรรลุเป้าหมายอยู่รอบตัวคุณ สัปดาห์นี้เหมาะกับการลงมือทำในสิ่งที่วางแผนไว้",
      challenges: "อาจมีอุปสรรคเล็กน้อย แต่ด้วยความมุ่งมั่นและการปรับตัว คุณจะผ่านพ้นไปได้",
      advice: "จงรักษาความสมดุลระหว่างการทำงานและการพักผ่อน อย่าลืมดูแลสุขภาพจิตใจ"
    }.freeze

    MONTHLY_TEXT = {
      overview: "เดือนนี้เป็นช่วงเวลาที่ดีสำหรับการพัฒนาและเติบโต พลังงานเชิงบวกจะช่วยผลักดันให้คุณก้าวหน้า",
      career: "โอกาสในการทำงานและความก้าวหน้าในอาชีพการงานมีแนวโน้มที่ดี เหมาะกับการนำเสนอไอเดียใหม่ๆ",
      love: "ความสัมพันธ์มีความราบรื่น คนโสดอาจพบเนื้อคู่ คนมีคู่ควรใช้เวลาร่วมกันมากขึ้น",
      health: "สุขภาพโดยรวมดี แต่ควรออกกำลังกายสม่ำเสมอและดูแลการพักผ่อน",
      finance: "การเงินมีเสถียรภาพ มีโอกาสได้รับรายได้เพิ่ม แต่ควรวางแผนการใช้จ่ายอย่างรอบคอบ"
    }.freeze

    def initialize(birth_date)
      @birth_date = to_date(birth_date, :birth_date)
    end

    def daily(date)
      date = to_date(date, :on)
      number = fortune_number(date.day)

      {
        date: format_date(date),
        life_path: life_path_number,
        fortune_number: number,
        luck_score: luck_score(number, date),
        lucky_color: LUCKY_COLORS.fetch(number),
        lucky_direction: LUCKY_DIRECTIONS.fetch(number),
        prediction: DAILY_PREDICTIONS.fetch(number),
        advice: DAILY_ADVICE.fetch(number)
      }
    end

    def weekly(date)
      date = to_date(date, :on)
      number = fortune_number(date.cweek)
      monday = date - (date.cwday - 1)

      {
        week_start: format_date(monday),
        week_end: format_date(monday + 6),
        fortune_number: number,
        theme: WEEKLY_THEMES.fetch(number),
        **WEEKLY_TEXT
      }
    end

    def monthly(date)
      date = to_date(date, :on)

      {
        month: date.strftime("%B %Y"),
        fortune_number: fortune_number(date.month),
        **MONTHLY_TEXT
      }
    end

    # Digits of the birth date, added together until one digit is left.
    def life_path_number
      sum = @birth_date.strftime("%d%m%Y").to_i.digits.sum
      sum = sum.digits.sum while sum > 9
      sum
    end

    private

    # 1 to 9
    def fortune_number(period)
      number = (life_path_number + period) % 9
      number.zero? ? 9 : number
    end

    def luck_score(number, date)
      (number * 10 + date.wday * 2) % 100
    end

    def format_date(date)
      date.strftime("%d/%m/%Y")
    end

    def to_date(value, name)
      return value.to_date if value.is_a?(Date) || value.is_a?(Time)

      raise ArgumentError, "#{name} must be a Date or Time, got #{value.inspect}"
    end
  end
end
