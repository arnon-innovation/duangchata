class FortuneCalculator
  def initialize(member)
    @member = member
  end

  def daily_fortune(date = Date.current)
    return nil unless @member.completed_profile?

    # คำนวณดวงรายวันจาก birth_date และ date
    result = calculate_daily_fortune(date)

    FortuneReading.find_or_create_by(
      member: @member,
      reading_date: date,
      reading_type: "daily"
    ) do |reading|
      reading.result = result
    end
  end

  def weekly_fortune(date = Date.current)
    return nil unless @member.completed_profile?

    result = calculate_weekly_fortune(date)

    FortuneReading.find_or_create_by(
      member: @member,
      reading_date: date.beginning_of_week,
      reading_type: "weekly"
    ) do |reading|
      reading.result = result
    end
  end

  def monthly_fortune(date = Date.current)
    return nil unless @member.completed_profile?

    result = calculate_monthly_fortune(date)

    FortuneReading.find_or_create_by(
      member: @member,
      reading_date: date.beginning_of_month,
      reading_type: "monthly"
    ) do |reading|
      reading.result = result
    end
  end

  private

  def calculate_daily_fortune(date)
    # คำนวณดวงรายวันแบบง่าย (ใช้ life path number + วันที่)
    life_path = life_path_number
    day_number = date.day
    fortune_number = (life_path + day_number) % 9
    fortune_number = 9 if fortune_number == 0

    {
      date: date.strftime("%d/%m/%Y"),
      life_path: life_path,
      fortune_number: fortune_number,
      luck_score: calculate_luck_score(fortune_number, date),
      lucky_color: lucky_color(fortune_number),
      lucky_direction: lucky_direction(fortune_number),
      prediction: daily_prediction(fortune_number, date),
      advice: daily_advice(fortune_number)
    }.to_json
  end

  def calculate_weekly_fortune(date)
    life_path = life_path_number
    week_number = date.cweek
    fortune_number = (life_path + week_number) % 9
    fortune_number = 9 if fortune_number == 0

    {
      week_start: date.beginning_of_week.strftime("%d/%m/%Y"),
      week_end: date.end_of_week.strftime("%d/%m/%Y"),
      fortune_number: fortune_number,
      theme: weekly_theme(fortune_number),
      opportunities: weekly_opportunities(fortune_number),
      challenges: weekly_challenges(fortune_number),
      advice: weekly_advice(fortune_number)
    }.to_json
  end

  def calculate_monthly_fortune(date)
    life_path = life_path_number
    month_number = date.month
    fortune_number = (life_path + month_number) % 9
    fortune_number = 9 if fortune_number == 0

    {
      month: date.strftime("%B %Y"),
      fortune_number: fortune_number,
      overview: monthly_overview(fortune_number),
      career: monthly_career(fortune_number),
      love: monthly_love(fortune_number),
      health: monthly_health(fortune_number),
      finance: monthly_finance(fortune_number)
    }.to_json
  end

  def life_path_number
    # คำนวณ Life Path Number จากวันเกิด
    birth_date = @member.birth_date
    return 1 unless birth_date

    digits = birth_date.strftime("%d%m%Y").chars.map(&:to_i)
    sum = digits.sum

    # รีดิวซ์เป็นเลขหลักเดียว
    while sum > 9
      sum = sum.to_s.chars.map(&:to_i).sum
    end

    sum
  end

  def calculate_luck_score(fortune_number, date)
    base_score = fortune_number * 10
    day_modifier = date.wday * 2
    (base_score + day_modifier) % 100
  end

  def lucky_color(number)
    colors = {
      1 => "แดง", 2 => "ส้ม", 3 => "เหลือง",
      4 => "เขียว", 5 => "ฟ้า", 6 => "น้ำเงิน",
      7 => "ม่วง", 8 => "ชมพู", 9 => "ทอง"
    }
    colors[number] || "ขาว"
  end

  def lucky_direction(number)
    directions = {
      1 => "ทิศเหนือ", 2 => "ทิศตะวันออกเฉียงเหนือ", 3 => "ทิศตะวันออก",
      4 => "ทิศตะวันออกเฉียงใต้", 5 => "ทิศใต้", 6 => "ทิศตะวันตกเฉียงใต้",
      7 => "ทิศตะวันตก", 8 => "ทิศตะวันตกเฉียงเหนือ", 9 => "ตรงกลาง"
    }
    directions[number] || "ทิศเหนือ"
  end

  def daily_prediction(number, date)
    predictions = {
      1 => "วันนี้เป็นวันที่ดีสำหรับการเริ่มต้นสิ่งใหม่ๆ พลังงานของคุณอยู่ในช่วงสูงสุด",
      2 => "วันนี้เหมาะกับการทำงานร่วมกับผู้อื่น ความสัมพันธ์จะราบรื่น",
      3 => "ความคิดสร้างสรรค์ของคุณไหลลื่น เหมาะกับงานที่ต้องใช้จินตนาการ",
      4 => "วันนี้ควรมุ่งเน้นความมั่นคงและการวางแผนระยะยาว",
      5 => "การเปลี่ยนแปลงอาจเกิดขึ้น ยอมรับและปรับตัวให้ทันกับสถานการณ์",
      6 => "ความรับผิดชอบและความสัมพันธ์ในครอบครัวเป็นสิ่งสำคัญวันนี้",
      7 => "วันนี้เหมาะกับการค้นหาความรู้ใหม่และการพัฒนาตนเอง",
      8 => "โชคลาภด้านการเงินและความสำเร็จในงานอาชีพมาเยือน",
      9 => "ความเมตตาและการให้เป็นสิ่งที่จะนำพาความสุขมาสู่คุณ"
    }
    predictions[number] || "วันนี้เป็นวันที่ดี มีพลังบวกล้อมรอบคุณ"
  end

  def daily_advice(number)
    advices = {
      1 => "กล้าตัดสินใจและเชื่อมั่นในตัวเอง",
      2 => "รับฟังความคิดเห็นของผู้อื่นและทำงานเป็นทีม",
      3 => "แสดงออกอย่างสร้างสรรค์และสนุกกับสิ่งที่ทำ",
      4 => "มีวินัยและมุ่งมั่นกับเป้าหมาย",
      5 => "เปิดใจรับสิ่งใหม่และยืดหยุ่น",
      6 => "ดูแลคนที่คุณรักและรับผิดชอบต่อหน้าที่",
      7 => "ใช้เวลาในการคิดทบทวนและเรียนรู้",
      8 => "มุ่งมั่นทำงานและจัดการการเงินอย่างชาญฉลาด",
      9 => "มอบความช่วยเหลือและแบ่งปันความรู้"
    }
    advices[number] || "ทำตามใจและเชื่อในสัญชาตญาณของคุณ"
  end

  def weekly_theme(number)
    themes = {
      1 => "การเริ่มต้นและความเป็นผู้นำ",
      2 => "ความสัมพันธ์และความร่วมมือ",
      3 => "ความคิดสร้างสรรค์และการสื่อสาร",
      4 => "ความมั่นคงและการทำงานหนัก",
      5 => "การเปลี่ยนแปลงและการผจญภัย",
      6 => "ความรับผิดชอบและครอบครัว",
      7 => "การเรียนรู้และปัญญา",
      8 => "ความสำเร็จและความมั่งคั่ง",
      9 => "ความเมตตาและการให้"
    }
    themes[number] || "สัปดาห์แห่งความสมดุล"
  end

  def weekly_opportunities(number)
    "โอกาสในการพัฒนาตนเองและบรรลุเป้าหมายอยู่รอบตัวคุณ สัปดาห์นี้เหมาะกับการลงมือทำในสิ่งที่วางแผนไว้"
  end

  def weekly_challenges(number)
    "อาจมีอุปสรรคเล็กน้อย แต่ด้วยความมุ่งมั่นและการปรับตัว คุณจะผ่านพ้นไปได้"
  end

  def weekly_advice(number)
    "จงรักษาความสมดุลระหว่างการทำงานและการพักผ่อน อย่าลืมดูแลสุขภาพจิตใจ"
  end

  def monthly_overview(number)
    "เดือนนี้เป็นช่วงเวลาที่ดีสำหรับการพัฒนาและเติบโต พลังงานเชิงบวกจะช่วยผลักดันให้คุณก้าวหน้า"
  end

  def monthly_career(number)
    "โอกาสในการทำงานและความก้าวหน้าในอาชีพการงานมีแนวโน้มที่ดี เหมาะกับการนำเสนอไอเดียใหม่ๆ"
  end

  def monthly_love(number)
    "ความสัมพันธ์มีความราบรื่น คนโสดอาจพบเนื้อคู่ คนมีคู่ควรใช้เวลาร่วมกันมากขึ้น"
  end

  def monthly_health(number)
    "สุขภาพโดยรวมดี แต่ควรออกกำลังกายสม่ำเสมอและดูแลการพักผ่อน"
  end

  def monthly_finance(number)
    "การเงินมีเสถียรภาพ มีโอกาสได้รับรายได้เพิ่ม แต่ควรวางแผนการใช้จ่ายอย่างรอบคอบ"
  end
end
