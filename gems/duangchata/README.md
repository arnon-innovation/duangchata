# duangchata

คู่มืออ้างอิงของ gem `duangchata` สำหรับผูกดวงจากวันเวลาเกิด ภาพรวมของโปรเจกต์อยู่ใน [README หลัก](https://github.com/arnon-innovation/duangchata#readme)

## ติดตั้ง

ใช้ได้กับ Ruby 3.3 ขึ้นไป ไม่ต้องมี Rails ฐานข้อมูล หรือ gem อื่น ยังไม่ได้เผยแพร่บน RubyGems จึงต้องดึงจาก GitHub ใส่ใน `Gemfile`:

```ruby
gem "duangchata", git: "https://github.com/arnon-innovation/duangchata", glob: "gems/duangchata/*.gemspec"
```

ถ้าไม่ได้ใช้ Rails ให้เรียก `require "duangchata"` เอง

## ผูกดวงจากวันเวลาเกิด

```ruby
born = Time.new(1987, 12, 2, 20, 30, 0, "+07:00")   # เวลานาฬิกาที่เกิด พร้อมเขตเวลาของที่นั่นในวันนั้น
bangkok = { latitude: 13.75, longitude: 100.5 }

Duangchata.western(time: born, **bangkok)            # ลัคนา 12 เรือน ดาว มุมดาว
Duangchata.thai(time: born, **bangkok)               # ลัคนา ภพ ดาว ๑-๐ ฤกษ์ ทักษา ดาวเสวยอายุ เลข 7 ตัว
Duangchata.chinese(time: born, gender: :female)      # ปาจื้อ (四柱) และจื่อเวย (紫微斗數)
Duangchata.human_design(time: born)                  # Type, Authority, Profile, Gates, Channels
Duangchata.gene_keys(time: born)                     # 11 ตำแหน่ง
```

- รองรับปีเกิด 1900-2100 และคืนค่าเป็น Hash ที่เป็นข้อมูลดวง ยังไม่มีคำทำนาย
- เวลาผิดไป 4 นาที ลัคนาจะเลื่อนราว 1 องศา เขตเวลาในอดีตและเวลาออมแสงต้องใส่ให้ถูกเอง
- ตะวันตกต้องมีพิกัดเสมอ ส่วนไทยถ้าไม่มีพิกัดจะไม่มีลัคนาและภพ
- จีนถ้าไม่ส่ง `gender:` จะไม่มีจื่อเวยและวัยจร

ตัวเลือกที่ต่างกันตามสำนัก:

| ศาสตร์ | ค่าเริ่มต้น | เปลี่ยนได้ด้วย |
|---|---|---|
| ตะวันตก | เรือน Placidus (ใช้ไม่ได้เหนือละติจูด 66°) | `house_system: :porphyry`, `:equal`, `:whole_sign` |
| จีน | เปลี่ยนวันเวลา 23:00 | `day_starts_at: 0` |
| จีน | ใช้เวลานาฬิกา | `true_solar_time: true` (ต้องมีพิกัด) |
| จื่อเวย | เดือนอธิกมาสวันที่ 16 เป็นต้นไปนับเป็นเดือนถัดไป | - |
| ไทย | นิรายนะ ลาหิรี นับภพตามราศี เปลี่ยนวัน 06:00 ราหูเฉลี่ย เปลี่ยนปีนักษัตรขึ้น 1 ค่ำ เดือน 5 | - |
| Human Design | โหนดจริง (true node) | - |

### ความแม่นยำที่ตรวจแล้ว

| ส่วน | เทียบกับ | ผล |
|---|---|---|
| ตำแหน่งดาว 11 ดวง | [NASA JPL Horizons](https://ssd.jpl.nasa.gov/horizons/) ดวงละ 1,386 วัน ปี 1900-2100 | คลาดเคลื่อนมากสุด 12 พิลิปดาที่ดวงจันทร์ ดวงอื่นไม่เกิน 3 ส่วนโหนดจริงไม่เกิน 1 ลิปดา |
| ปฏิทินจีน | [หอดูดาวฮ่องกง](https://www.hko.gov.hk/en/gts/time/conversion.htm) ทุกวัน ปี 1901-2100 | ต่าง 60 วันจาก 73,049 วัน และ 4 จาก 4,800 สารท |
| ปาจื้อ | [lunar-javascript](https://github.com/6tail/lunar-javascript) | เสาทั้งสี่ตรง 7 จาก 7 ดวง |
| จื่อเวย | [iztro](https://github.com/SylarLong/iztro) | ตรง 4 จาก 4 ดวง เฉพาะค่าที่แหล่งนั้นระบุไว้ ยังไม่พบผังเต็มให้เทียบ |
| ตะวันตก | [ผังของเจ้าหญิงไดอานา](https://www.astrotheme.com/Focus-Astro-celebrity-Diana-Spencer.php) | ลัคนาตรงถึงลิปดา |
| Human Design | [free-human-design](https://github.com/adamblvck/free-human-design) และ [OpenFate](https://openfate.ai/human-design-validation-v1.json) | ตรง 130 จาก 130 ตำแหน่ง และ 4 จาก 4 ดวง |
| ปฏิทินไทย | [วันมาฆบูชา](https://th.wikipedia.org/wiki/วันมาฆบูชา) [วิสาขบูชา](https://th.wikipedia.org/wiki/วันวิสาขบูชา) และ[ลอยกระทง](https://th.wikipedia.org/wiki/วันลอยกระทง) 15 ปี | ตรง 29 จาก 35 วัน ที่เหลือต่าง 1 วัน |
| นวางศ์และตรียางศ์ | [คัมภีร์โหราศาสตร์ไทยมาตรฐานฉบับสมบูรณ์](https://th.wikisource.org/wiki/คัมภีร์โหราศาสตร์ไทยมาตรฐานฉบับสมบูรณ์/วัน_เดือน_ปี_วงกลม_จักรราศี) | ตรงทั้ง 108 และ 36 ช่อง |
| เลข 7 ตัว | [ตัวอย่างที่ 1](https://silpakornaugur.blogspot.com/2010/09/7.html) [ตัวอย่างที่ 2 และ 3](http://seehorasat.blogspot.com/2009/06/7.html) | ตรง 3 จาก 3 |

"ถูกต้อง" ในที่นี้คือคำนวณตามหลักของแต่ละศาสตร์ ไม่ได้แปลว่าคำทำนายจะเกิดขึ้นจริง

### ส่วนที่ยังยืนยันไม่ได้

- **ผังไทยทั้งดวง:** ยังไม่พบผังตัวอย่างที่มีทั้งเวลา สถานที่ และตำแหน่งดาวครบ ควรให้โหรไทยตรวจก่อนใช้จริง
- **อยนางศ์:** ใช้ค่าอ้างอิงลาหิรีเดียวกับ Swiss Ephemeris แต่ค่าที่ myhora แสดงมากกว่า 1 ลิปดา ดาวที่อยู่ชิดขอบราศีอาจต่างกัน
- **Human Design ใกล้ขอบ Gate:** ดาวที่อยู่ห่างขอบไม่ถึง 1 ลิปดาอาจได้ Gate และ Authority ต่างจากโปรแกรมอื่น พบแล้ว 1 ดวงเมื่อเทียบกับ free-human-design
- **เกตุไทย (๙):** ใช้รอบ 679 วัน เทียบได้กับตัวอย่างเดียว
- **ราศีกุมภ์:** เจ้าเรือนคือราหู ส่วนเจ้านวางศ์และตรียางศ์คือเสาร์ และเสาร์เป็นเกษตรเฉพาะมังกร ตามตำราข้างต้น บางสำนักนับต่างจากนี้
- **เวลาเปลี่ยนวัน:** ใช้ 06:00 น. แต่ตำราข้างต้นนับจากพระอาทิตย์ขึ้น
- **ปฏิทินจันทรคติไทย:** ใช้ตารางปีของ [python-holidays](https://github.com/vacanza/holidays) มีเฉพาะปี 1914-2100 นอกช่วงนี้จะไม่มีวันจันทรคติ ปีนักษัตร และเลข 7 ตัว
- **ปฏิทินจีน:** วันขึ้นเดือน 28 กันยายน 2057 และ 7 สิงหาคม 2097 อยู่ห่างเที่ยงคืนไม่กี่วินาที จึงอาจต่างจากปฏิทินอื่น 1 วัน
- **ยังไม่ทำ:** สุริยยาตร์ อันโตนาที เลข 7 ตัวแบบ 9 ฐาน ชื่อ Incarnation Cross และ Codon Rings

### สร้างตารางดาวใหม่

`lib/duangchata/astronomy/tables.rb` สร้างจาก VSOP87D และข้อมูล JPL ด้วย `tools/build_ephemeris.py` (ต้องมี Python และ numpy) ใช้ gem ตามปกติไม่ต้องรัน

## คำทำนายจากวันเกิด

สูตรเลขศาสตร์อย่างง่าย ใช้แค่วันเกิด ไม่เกี่ยวกับการผูกดวงข้างบน

```ruby
Duangchata.daily(birth_date: Date.new(1990, 5, 1))
# => { date: "27/12/2026", life_path: 7, fortune_number: 7, luck_score: 70, lucky_color: "ม่วง", ... }

Duangchata.weekly(birth_date: birth_date, on: Date.new(2026, 12, 27))
Duangchata.monthly(birth_date: birth_date)
```

- คืนค่าเป็น Hash และไม่บันทึกอะไร
- ถ้าไม่ส่ง `on:` จะใช้วันนี้ตามเวลาไทย
- รับเฉพาะ `Date` หรือ `Time` ค่าอื่นจะได้ `ArgumentError`
- คำทำนายรายเดือน และรายสัปดาห์ยกเว้น `theme` ยังเป็นข้อความเดียวกันทุกคน

## PromptPay

```ruby
Duangchata::PromptPay.payload(
  account: "0812345678",      # เบอร์มือถือ 10 หลัก, เลขผู้เสียภาษี 13 หลัก หรือ e-Wallet 15 หลัก
  amount: 100,
  reference: "PAY123",
  merchant_name: "My Shop"    # ตัวอักษร ASCII ไม่เกิน 25 ตัว
)
# => "000201010212..." นำไปวาดเป็น QR ด้วย gem เช่น rqrcode

Duangchata::PromptPay.valid_account?("12345") # => false
```

gem นี้สร้างแค่ข้อความใน QR ไม่ได้ตรวจว่าเงินเข้าแล้วหรือยัง

## รันเทสต์

```bash
cd gems/duangchata
bundle install
bundle exec rake test
```

## สิทธิ์การใช้งาน

gem นี้ใช้สัญญาอนุญาต [MIT](LICENSE) นำไปใช้ แก้ไข และขายต่อได้ โดยต้องคงข้อความลิขสิทธิ์ไว้ ที่มาของข้อมูลจากผู้อื่นอยู่ใน [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)

Human Design และ Gene Keys เป็นงานและเครื่องหมายการค้าของเจ้าของ gem นี้มีเฉพาะผลคำนวณและชื่อฉักลักษณ์อี้จิงที่เขียนเอง ไม่มีคำบรรยายของเขา ควรตรวจสิทธิ์ก่อนใช้ชื่อเหล่านี้ในเชิงพาณิชย์ ([Jovian Archive](https://www.jovianarchive.com/pages/terms-and-conditions), [Gene Keys](https://genekeys.com/terms-and-conditions))
