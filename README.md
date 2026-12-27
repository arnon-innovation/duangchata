# duangchata (ดวงชะตา)

Ruby gem สำหรับผูกดวงจากวัน เวลา และสถานที่เกิด รองรับโหราศาสตร์ตะวันตก ไทย จีน และ Human Design ใช้ได้กับโปรเจกต์ Ruby ทุกแบบ ไม่ต้องมี Rails

*Birth charts in plain Ruby: Western, Thai and Chinese (BaZi, Zi Wei Dou Shu) astrology, Human Design and Gene Keys. No dependencies.*

## ติดตั้ง

ต้องมี Ruby 3.3 ขึ้นไป ใส่ใน `Gemfile` แล้วรัน `bundle install`:

```ruby
gem "duangchata", git: "https://github.com/arnon-innovation/duangchata", glob: "gems/duangchata/*.gemspec"
```

ยังไม่ได้เผยแพร่บน RubyGems จึงใช้ `gem install` ไม่ได้

## ตัวอย่าง

```ruby
require "duangchata"

born = Time.new(1987, 12, 2, 20, 30, 0, "+07:00")   # เวลานาฬิกาที่เกิด พร้อมเขตเวลา
bangkok = { latitude: 13.75, longitude: 100.5 }

chart = Duangchata.thai(time: born, **bangkok)
chart[:lagna].values_at(:sign, :degree)             # => ["เมถุน", 24]
chart[:planets][:moon].values_at(:sign, :house)     # => ["เมษ", "ลาภะ"]

design = Duangchata.human_design(time: born)
design.values_at(:type, :profile, :authority)       # => [:projector, "5/1", :splenic]
```

## ทำอะไรได้

| เรียกใช้ | ได้อะไร |
|---|---|
| `Duangchata.western` | ลัคนา 12 เรือน ดาว และมุมดาว |
| `Duangchata.thai` | ลัคนา ภพ มาตรฐานดาว นวางศ์ ตรียางศ์ ฤกษ์ ทักษา ดาวเสวยอายุ และเลข 7 ตัว |
| `Duangchata.chinese` | ปาจื้อ (BaZi) และจื่อเวย (Zi Wei Dou Shu) |
| `Duangchata.human_design` | Type, Authority, Profile, Gates และ Channels |
| `Duangchata.gene_keys` | 11 ตำแหน่ง |
| `Duangchata.daily`, `weekly`, `monthly` | คำทำนายอย่างง่ายจากวันเกิด |
| `Duangchata::PromptPay.payload` | ข้อความสำหรับสร้าง QR PromptPay |

ผลที่ได้เป็น Hash ของข้อมูลดวง ยังไม่มีคำทำนายจากผังดวง รองรับปีเกิด 1900-2100

ตัวเลือกของแต่ละสำนักและวิธีใช้ทั้งหมดอยู่ใน[คู่มือของ gem](gems/duangchata/README.md)

## เชื่อถือได้แค่ไหน

- **ตำแหน่งดาว:** เทียบกับ NASA JPL ต่างไม่เกิน 12 พิลิปดา ยกเว้นโหนดจริงที่ต่างไม่เกิน 1 ลิปดา
- **ปฏิทินจีน:** ตรงกับหอดูดาวฮ่องกง 72,989 จาก 73,049 วัน
- **ปาจื้อและ Human Design:** ตรงกับแหล่งอ้างอิง 7 จาก 7 ดวง และ 4 จาก 4 ดวง
- **ผังไทยและจื่อเวยแบบเต็มดวง:** ยังไม่มีผังอ้างอิงให้เทียบ ควรให้ผู้รู้ตรวจก่อนใช้จริง

ความถูกต้องในที่นี้คือคำนวณตามหลักของแต่ละศาสตร์ ไม่ได้แปลว่าคำทำนายจะเกิดขึ้นจริง ดู[ผลเทียบและข้อจำกัดทั้งหมด](gems/duangchata/README.md#ความแม่นยำที่ตรวจแล้ว)

## ใน repo นี้มีอะไร

| ที่อยู่ | คืออะไร |
|---|---|
| [`gems/duangchata`](gems/duangchata/README.md) | ตัว gem |
| [เว็บและ LINE Bot](docs/web-app.md) | แอป Rails ชื่อ Ounrak Fate ที่ใช้ gem นี้ ยังไม่พร้อมรับเงินจริง |
| [`docs/adr`](docs/adr) | เหตุผลของการตัดสินใจด้านสถาปัตยกรรม |

## พัฒนาต่อ

เทสต์ของ gem ไม่ต้องใช้ Rails:

```bash
cd gems/duangchata && bundle install && bundle exec rake test
```

เทสต์ของเว็บใช้ `bin/rails test` ที่โฟลเดอร์หลัก ก่อนเปิด PR ให้รัน `bin/rubocop` และ `bin/brakeman` ด้วย เพราะ CI ตรวจทั้งสองอย่าง

## สิทธิ์การใช้งาน

- **gem ใน `gems/duangchata`:** [MIT](gems/duangchata/LICENSE) นำไปใช้ แก้ไข และขายต่อได้
- **ส่วนอื่นของ repo รวมถึงเว็บและ LINE Bot:** สงวนลิขสิทธิ์ (All rights reserved) เปิดให้อ่านได้ แต่ห้ามนำไปใช้โดยไม่ได้รับอนุญาตเป็นลายลักษณ์อักษร

Human Design และ Gene Keys เป็นเครื่องหมายการค้าของเจ้าของ สัญญา MIT ไม่ได้ให้สิทธิ์ใช้ชื่อเหล่านี้ในเชิงพาณิชย์
