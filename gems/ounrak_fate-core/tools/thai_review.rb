# Writes the sample Thai charts that an astrologer checks by hand, as a printable page.
#
#   ruby tools/thai_review.rb review.html
#
# The births are made up. Each one sits on a rule that schools or sources disagree about.
require_relative "../lib/ounrak_fate/core"

T = OunrakFate::Thai
SAMPLES = [
  { time: [ 1976, 9, 6, 10, 24 ], place: "กรุงเทพฯ", at: [ 13.75, 100.5 ],
    ask: [ "ลัคนาและภพทั้ง 12 ตรงหรือไม่ ถ้าใช้อันโตนาทีได้ลัคนาราศีและองศาใด", "ฤกษ์ บาทฤกษ์ และดิถีของจันทร์ตรงหรือไม่" ] },
  { time: [ 1985, 5, 26, 5, 55 ], place: "เชียงใหม่", at: [ 18.79, 98.98 ],
    ask: [ "เกิด 05:55 น. ซึ่งก่อน 06:00 น. แต่พระอาทิตย์ขึ้นแล้ว นับเป็นคนเกิดวันเสาร์หรือวันอาทิตย์", "วันจันทรคติควรนับของวันใด" ] },
  { time: [ 1991, 3, 7, 4, 40 ], place: "ขอนแก่น", at: [ 16.43, 102.83 ],
    ask: [ "เช้ามืดวันพฤหัสบดี นับเป็นพุธกลางคืนและเริ่มที่ราหูหรือไม่", "เกิดเดือน 4 ใช้ปีมะเมียหรือมะแม และปีนักษัตรเปลี่ยนวันใด" ] },
  { time: [ 1987, 4, 14, 10, 58 ], place: "นครราชสีมา", at: [ 14.97, 102.1 ],
    ask: [ "อาทิตย์อยู่ชิดขอบราศีมาก ปฏิทินของท่านให้อยู่เมษหรือมีน และกี่องศา", "ถ้าอาทิตย์อยู่มีน ท่านใช้ปฏิทินหรืออยนางศ์ใด" ] },
  { time: [ 1969, 8, 6, 13, 20 ], place: "สงขลา", at: [ 7.2, 100.6 ],
    ask: [ "เกิดเดือน 8 หลัง ตรงกับปฏิทินของท่านหรือไม่", "เลข 7 ตัว ฐานเดือนของเดือน 8 หลัง เริ่มที่ 1 เหมือนเดือน 8 แรกหรือไม่" ] }
].freeze

WEEKDAYS = %w[อาทิตย์ จันทร์ อังคาร พุธ พฤหัสบดี ศุกร์ เสาร์].freeze
MONTHS = %w[มกราคม กุมภาพันธ์ มีนาคม เมษายน พฤษภาคม มิถุนายน กรกฎาคม สิงหาคม กันยายน ตุลาคม พฤศจิกายน ธันวาคม].freeze
SIGNS = OunrakFate::Zodiac::SIGNS
CHECK = '<td class="mark">☐</td><td class="fix"></td>'.freeze

def number(planet) = T::PLANETS[planet].first
def named(planet) = T::PLANETS[planet].join(" ")
def degrees(place) = format("%d° %02d′", place[:degree], place[:minute])
def born(sample) = Time.new(*sample[:time], 0, "+07:00")

def day(time)
  "วัน#{WEEKDAYS[time.wday]}ที่ #{time.day} #{MONTHS[time.month - 1]} พ.ศ. #{time.year + 543}"
end

def table(head, rows, name = nil)
  "<table class=\"#{name}\"><thead><tr>#{head.map { |cell| "<th>#{cell}</th>" }.join}</tr></thead><tbody>" \
    "#{rows.map { |row| "<tr>#{row.map { |cell| cell.start_with?('<td') ? cell : "<td>#{cell}</td>" }.join}</tr>" }.join}</tbody></table>"
end

# เมษ at the top, then against the clock.
def wheel(chart)
  at = ->(radius, angle) { [ 160 + radius * Math.cos(angle * Math::PI / 180), 160 - radius * Math.sin(angle * Math::PI / 180) ].map { |n| n.round(1) } }
  lines = Array.new(12) do |sign|
    from, to = at[52, 75 + 30 * sign], at[154, 75 + 30 * sign]
    "<line x1=\"#{from[0]}\" y1=\"#{from[1]}\" x2=\"#{to[0]}\" y2=\"#{to[1]}\"/>"
  end
  labels = SIGNS.each_with_index.map do |sign, index|
    x, y = at[141, 90 + 30 * index]
    held = chart[:planets].values.select { |planet| planet[:sign] == sign }.map { |planet| planet[:number] }
    held.unshift("ล") if chart[:lagna][:sign] == sign
    marks = held.each_slice(3).with_index.map do |row, level|
      row.each_with_index.map do |mark, place|
        px, py = at[112 - 26 * level, 90 + 30 * index - (place - (row.size - 1) / 2.0) * (level.zero? ? 8.5 : 11)]
        "<text class=\"#{mark == 'ล' ? 'lagna' : 'planet'}\" x=\"#{px}\" y=\"#{py}\">#{mark}</text>"
      end.join
    end.join
    "<text class=\"sign\" x=\"#{x}\" y=\"#{y}\">#{sign}</text>#{marks}"
  end
  "<svg viewBox=\"0 0 320 320\"><circle cx=\"160\" cy=\"160\" r=\"154\"/><circle cx=\"160\" cy=\"160\" r=\"128\"/>" \
    "<circle cx=\"160\" cy=\"160\" r=\"52\"/>#{lines.join}#{labels.join}<text class=\"sign\" x=\"160\" y=\"160\">ราศีจักร</text></svg>"
end

def chart_pages(sample, index)
  time = born(sample)
  chart = OunrakFate.thai(time: time, latitude: sample[:at][0], longitude: sample[:at][1])
  birth_day = chart[:birth_day]
  mansion = chart[:moon_mansion]
  position = ->(place) { [ place[:sign], degrees(place), number(place[:navamsa][:lord]), number(place[:triyamsa][:lord]) ] }
  planets = [ [ "ล ลัคนา", *position[chart[:lagna]], "ตนุ", "", CHECK ] ] +
    chart[:planets].map { |key, planet| [ named(key), *position[planet], planet[:house], planet[:standards].join(", "), CHECK ] }
  numbers = birth_day[:seven_numbers]
  bases = { day: "วัน", month: "เดือน", year: "ปี" }.map { |base, name| [ "ฐาน#{name}", *numbers[base].map { |place, value| "<b>#{value}</b><small>#{place}</small>" }, CHECK ] }
  rotation = birth_day[:wheel].map { |place| [ place[:role], named(place[:planet]), place[:letters], CHECK ] }
  ages = birth_day[:periods].map { |period| [ named(period[:planet]), "#{period[:from_age]}-#{period[:to_age]} ปี", CHECK ] }
  parts = birth_day[:periods].first[:parts].map { |part| "#{number(part[:planet])} ถึง #{format('%.2f', part[:to_age])}" }.join(" · ")
  title = "<h2>ดวงที่ #{index + 1}</h2><p class=\"birth\">#{day(time)} เวลา #{time.strftime('%H:%M')} น. #{sample[:place]} (#{sample[:at][0]}° เหนือ, #{sample[:at][1]}° ตะวันออก)</p>"

  <<~HTML
    <section>#{title}
      <div class="top">#{wheel(chart)}
        <div>#{table(%w[รายการ ค่า ถูก แก้เป็น], [
          [ "วันเกิดทางโหร", birth_day[:weekday], CHECK ], [ "จันทรคติ", birth_day[:lunar_date], CHECK ], [ "ปีนักษัตร", birth_day[:animal], CHECK ],
          [ "ฤกษ์จันทร์", "#{mansion[:number]} #{mansion[:name]} บาท #{mansion[:part]}", CHECK ], [ "หมวดฤกษ์", mansion[:group], CHECK ],
          [ "ดิถี", chart[:lunar_day].to_s, CHECK ], [ "อยนางศ์", degrees({ degree: chart[:ayanamsa].floor, minute: (chart[:ayanamsa] % 1 * 60).floor }), CHECK ]
        ], "facts")}</div></div>
      <h3>ตำแหน่งดาว</h3>
      #{table([ "ดาว", "ราศี", "องศา", "นวางศ์", "ตรียางศ์", "ภพ", "มาตรฐาน", "ถูก", "แก้เป็น" ], planets, "planets")}
    </section>
    <section>#{title}
      <div class="pair"><div><h3>ทักษา</h3>#{table(%w[ตำแหน่ง ดาว อักษร ถูก แก้เป็น], rotation)}</div>
      <div><h3>ดาวเสวยอายุ</h3>#{table(%w[ดาว ช่วงอายุ ถูก แก้เป็น], ages)}</div></div>
      <p class="note">ดาวแทรกในช่วงแรก (อายุที่สิ้นสุด): #{parts}</p>
      <h3>เลข 7 ตัว 4 ฐาน</h3>
      #{table([ "ฐาน", *Array.new(7, ""), "ถูก", "แก้เป็น" ], bases + [ [ "ผลรวม", *numbers[:sums].map { |sum| "<b>#{sum}</b>" }, CHECK ] ], "seven")}
      <h3>คำถามเฉพาะดวงนี้</h3>
      #{sample[:ask].map.with_index { |question, n| "<div class=\"ask\"><p>#{n + 1}. #{question}</p><i></i></div>" }.join}
    </section>
  HTML
end

def standard_rows
  T::HOME.keys.map do |planet|
    signs = ->(*list) { list.map { |sign| SIGNS[sign % 12] }.join(", ") }
    [ named(planet), signs[*T::HOME[planet]], signs[*T::HOME[planet].map { |sign| sign + 6 }],
      *[ T::EXALTED, T::GREAT_WHEEL, T::ROYAL_LUCK ].flat_map { |rule| [ signs[rule[planet]], signs[rule[planet] + 6] ] }, CHECK ]
  end
end

RULES = [
  [ "จักรราศี", "นิรายนะ ลาหิรี (ไม่ใช่สุริยยาตร์)" ], [ "ลัคนา", "คำนวณจากดาราศาสตร์ ตามเวลานาฬิกาและพิกัด ไม่ใช้อันโตนาที" ],
  [ "ภพ", "นับทั้งราศี เริ่มจากราศีที่ลัคนาอยู่" ], [ "ราศีกุมภ์", "เจ้าเรือนคือราหู (๘) ส่วนเจ้านวางศ์และตรียางศ์คือเสาร์ (๗)" ], [ "ราหู (๘)", "ตำแหน่งเฉลี่ย" ],
  [ "เกตุ (๙)", "เกตุไทย เดินถอยหลังรอบละ 679 วัน" ], [ "เปลี่ยนวัน", "06:00 น. ตามนาฬิกา" ],
  [ "พุธกลางคืน", "18:00 ถึง 05:59 น. เริ่มที่ราหู" ], [ "เปลี่ยนปีนักษัตร", "ขึ้น 1 ค่ำ เดือน 5" ],
  [ "เสวยอายุ", "เริ่มที่ดาววันเกิด นับเต็มช่วงตั้งแต่แรกเกิด รวม 108 ปี" ], [ "ดาวแทรก", "เริ่มที่ดาวเสวยเอง ปีเสวย × ปีแทรก ÷ 108" ]
].freeze

STYLE = <<~CSS.freeze
  @page { size: A4; margin: 13mm }
  * { box-sizing: border-box }
  body { font: 10.5pt/1.5 Sarabun, "Sukhumvit Set", Thonburi, sans-serif; color: #1d1d1f; margin: 0 }
  section { padding: 3mm 0.3mm 0 0 } section + section { break-before: page }
  h1 { font-size: 20pt; line-height: 1.3; margin: 0 0 4mm } h2 { font-size: 16pt; margin: 0 } h3 { font-size: 11.5pt; margin: 5mm 0 1.5mm }
  p { margin: 0 0 2mm } ol { margin: 0; padding-left: 6mm } .birth { font-size: 11.5pt; margin-bottom: 3mm } .note { margin-top: 2mm; font-size: 9.5pt }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums } th, td { border: 0.3mm solid #b8b8bd; padding: 1mm 1.6mm; text-align: left }
  th { background: #f0f0f2; font-weight: 600; white-space: nowrap } tr { break-inside: avoid }
  .mark { width: 9mm; text-align: center; font-size: 12pt; line-height: 1 } .fix { width: 25mm } .planets .fix { width: 34mm } .planets td { height: 10mm } .rules { margin-top: 3mm }
  .planets td:first-child, .planets td:nth-child(3) { white-space: nowrap }
  .top { display: grid; grid-template-columns: 82mm 1fr; gap: 6mm; align-items: center } .pair { display: grid; grid-template-columns: 1.25fr 1fr; gap: 5mm }
  .pair .fix { width: 17mm } .pair table { font-size: 9.5pt } .pair td { height: 9mm }
  .seven td:not(.fix):not(.mark) { text-align: center } .seven td:first-child { text-align: left !important; white-space: nowrap } .seven b, .seven small { display: block } .seven small { font-size: 8pt }
  .standards { font-size: 9pt } .standards .fix { width: 20mm }
  .ask { margin-bottom: 3mm } .ask i { display: block; border-bottom: 0.3mm solid #8a8a90; height: 8mm }
  svg { width: 100% } svg circle, svg line { fill: none; stroke: #55555b; stroke-width: 0.9 }
  text { text-anchor: middle; dominant-baseline: central } .sign { font-size: 10.5px; fill: #55555b } .planet { font-size: 17px; font-weight: 600 } .lagna { font-size: 16px; font-weight: 700; fill: #b3261e }
CSS

first = <<~HTML
  <section>
    <h1>ผังดวงไทยตัวอย่าง 5 ดวง สำหรับให้โหรตรวจ</h1>
    <p>ระบบคำนวณดวงชุดนี้ด้วยสูตรที่เขียนขึ้นเอง จึงขอให้ท่านตรวจว่าตรงกับหลักโหราศาสตร์ไทยหรือไม่ ทุกดวงเป็นข้อมูลสมมติ ไม่ใช่บุคคลจริง</p>
    <h3>วิธีตรวจ</h3>
    <ol><li>ผูกดวงทั้ง 5 ด้วยปฏิทินของท่านก่อน จากตารางด้านล่าง แล้วจึงเปิดดูหน้าถัดไป</li>
    <li>ค่าที่ตรงให้ทำเครื่องหมายในช่อง “ถูก” ค่าที่ไม่ตรงให้เขียนค่าของท่านในช่อง “แก้เป็น”</li>
    <li>ตอบคำถามท้ายแต่ละดวง และตรวจหลักที่ใช้ในหน้าสุดท้าย</li></ol>
    <h3>ข้อมูลเกิด</h3>
    #{table([ "ดวง", "วันเกิด (ตามปฏิทินสากล)", "เวลา", "สถานที่", "พิกัด" ], SAMPLES.each_with_index.map { |sample, n| [ (n + 1).to_s, day(born(sample)), "#{born(sample).strftime('%H:%M')} น.", sample[:place], sample[:at].join(", ") ] })}
    <p class="note">เวลาเป็นเวลามาตรฐานไทย (UTC+7) ยังไม่ได้ตัดเวลาท้องถิ่น</p>
    <h3>ปฏิทินที่ท่านใช้ตรวจ</h3>
    <div class="ask"><p>ชื่อปฏิทินหรือโปรแกรม และอยนางศ์ที่ใช้</p><i></i></div>
    <div class="ask"><p>ผู้ตรวจ และวันที่ตรวจ</p><i></i></div>
  </section>
HTML

last = <<~HTML
  <section>
    <h2>หลักที่ระบบใช้</h2>
    #{table([ "เรื่อง", "หลักที่ใช้", "ถูก", "แก้เป็น" ], RULES.map { |rule| [ *rule, CHECK ] }, "rules")}
    <h3>มาตรฐานดาว</h3>
    #{table(%w[ดาว เกษตร ประ อุจจ์ นิจ มหาจักร จุลจักร ราชาโชค เทวีโชค ถูก แก้เป็น], standard_rows, "standards")}
    <h3>ความเห็นรวม</h3>
    <div class="ask"><p>ข้อที่ต้องแก้ก่อนนำไปใช้จริง</p><i></i><i></i></div>
  </section>
HTML

File.write(ARGV.fetch(0), "<!DOCTYPE html><html lang=\"th\"><meta charset=\"utf-8\"><title>ผังดวงไทยตัวอย่าง 5 ดวง</title><style>#{STYLE}</style><body>#{first}#{SAMPLES.each_with_index.map { |sample, n| chart_pages(sample, n) }.join}#{last}</body></html>")
