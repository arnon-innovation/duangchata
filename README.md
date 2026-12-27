# Ounrak Fate

เว็บและ LINE Bot สำหรับดูดวงจากวันเกิด จ่ายด้วยเครดิตที่เติมผ่าน PromptPay สร้างด้วย Ruby on Rails

สูตรดูดวงและ QR PromptPay แยกเป็น gem [`ounrak_fate-core`](gems/ounrak_fate-core/README.md) ที่ระบบ Ruby อื่นนำไปใช้ได้

> **สถานะ: ยังไม่พร้อมรับเงินจริง** แอปสร้าง QR ได้ แต่ยังไม่ได้เชื่อมต่อธนาคาร จึงยืนยันยอดเงินเองไม่ได้ ดู[ข้อจำกัด](#ข้อจำกัดตอนนี้)

## ทำอะไรได้

- **ดูดวง** รายวัน รายสัปดาห์ และรายเดือน ผ่านเว็บหรือแชต LINE
- **สมาชิก** สมัครด้วยอีเมล หรือเข้าสู่ระบบด้วย LINE
- **เติมเครดิต** เลือกแพ็กเกจ หรือกำหนดยอดเอง 50–10,000 บาท แล้วสแกน QR PromptPay ภายใน 15 นาที
- **ดูย้อนหลัง** ประวัติดูดวงและประวัติเติมเงิน

### เครดิต

| ดวง | เครดิต | เปิดซ้ำได้ฟรี |
|---|---|---|
| รายวัน | 1 | ถึงเที่ยงคืน |
| รายสัปดาห์ | 2 | ถึงวันอาทิตย์ |
| รายเดือน | 3 | ถึงสิ้นเดือน |

วันและเวลาทั้งหมดเป็นเวลาไทย

## เริ่มใช้งานในเครื่อง

ต้องมี Ruby 3.4.13 และ SQLite

```bash
git clone https://github.com/arnon-innovation/fate.git
cd fate
bundle install
bin/rails db:prepare
bin/rails server
```

เปิด http://localhost:3000 แล้วสมัครสมาชิกด้วยอีเมลได้เลย ไม่ต้องตั้งค่า LINE

ในเครื่อง การชำระเงินเป็นการจำลอง หลังสร้างรายการ 2 นาที ระบบจะสุ่มยืนยันยอดให้เอง **อย่าโอนเงินจริงไปที่ QR นี้**

## การตั้งค่า

ตั้งเป็น environment variable แอปไม่ได้อ่านไฟล์ `.env` เอง

| ตัวแปร | ใช้ทำอะไร | จำเป็นเมื่อ |
|---|---|---|
| `PROMPTPAY_ID` | บัญชีรับเงิน: เบอร์มือถือ 10 หลัก, เลขผู้เสียภาษี 13 หลัก หรือ e-Wallet 15 หลัก | ขึ้น production ถ้าไม่ตั้ง ระบบจะปิดการเติมเงิน |
| `APP_URL` | ที่อยู่เว็บ ใช้ทำลิงก์ในข้อความ LINE | ใช้ LINE Bot |
| `LINE_MESSAGING_CHANNEL_SECRET` | ตรวจว่า webhook มาจาก LINE จริง | ใช้ LINE Bot |
| `LINE_MESSAGING_CHANNEL_TOKEN` | ส่งข้อความหาสมาชิก | ใช้ LINE Bot |
| `LINE_CHANNEL_ID`, `LINE_CHANNEL_SECRET` | เข้าสู่ระบบด้วย LINE | ใช้ LINE Login |
| `LINE_REDIRECT_URI` | ที่อยู่ที่ LINE ส่งกลับหลังเข้าสู่ระบบ เช่น `https://example.com/auth/line/callback` | ใช้ LINE Login บน production |
| `SECRET_KEY_BASE` | เข้ารหัส session สร้างได้ด้วย `bin/rails secret` | ขึ้น production โดยไม่มี `RAILS_MASTER_KEY` |

ห้ามใส่ค่าจริงลงใน repo เพราะ repo นี้เป็นสาธารณะ

## LINE Bot

ตั้ง Webhook URL ใน LINE Developers Console เป็น `https://<โดเมนของคุณ>/line/webhook` ขั้นตอนทั้งหมดอยู่ใน [LINE_BOT_SETUP.md](LINE_BOT_SETUP.md)

| พิมพ์ | ได้อะไร |
|---|---|
| `ดูดวงวันนี้` หรือ `daily` | ดวงรายวัน |
| `ดูดวงสัปดาห์` หรือ `weekly` | ดวงรายสัปดาห์ |
| `ดูดวงเดือน` หรือ `monthly` | ดวงรายเดือน |
| `ประวัติ` หรือ `history` | ดวงล่าสุด 5 รายการ |
| `เครดิต` หรือ `credits` | เครดิตคงเหลือ |
| `เติมเครดิต` หรือ `topup` | แพ็กเกจและลิงก์เติมเงิน |
| `โปรไฟล์` หรือ `profile` | ข้อมูลของสมาชิก |
| `เมนู` หรือ `help` | คำสั่งทั้งหมด |

ตรวจการเชื่อมต่อกับ LINE:

```bash
bin/rails line:test_connection
```

## โครงสร้าง

| ที่อยู่ | หน้าที่ |
|---|---|
| `gems/ounrak_fate-core` | สูตรดูดวง ผูกดวงตะวันตก ไทย จีน Human Design และข้อมูล QR PromptPay ไม่ต้องใช้ Rails |
| `app/services/fortune_calculator.rb` | หักเครดิตและบันทึกดวง |
| `app/services/promptpay_qr_generator.rb` | วาดรูป QR |
| `app/services/payment_verification_service.rb` | ตรวจว่าเงินเข้าหรือยัง จุดที่ต้องต่อกับธนาคาร |
| `app/services/line_messaging.rb` | จุดเดียวที่ติดต่อกับ LINE |
| `app/controllers/line_webhook_controller.rb` | รับและตอบข้อความ LINE |

ใช้ Rails 8.1, Hotwire และ SQLite

## เทสต์

```bash
bin/rails test
```

```bash
cd gems/ounrak_fate-core && bundle install && bundle exec rake test
```

เทสต์ไม่ติดต่อ LINE จริง ก่อนเปิด PR ให้รัน `bin/rubocop` และ `bin/brakeman` ด้วย เพราะ CI ตรวจทั้งสองอย่าง

## ขึ้น production

มี `Dockerfile` และไฟล์ตั้งต้นของ Kamal ให้ แต่ [config/deploy.yml](config/deploy.yml) ยังเป็นค่าตัวอย่าง ต้องแก้เซิร์ฟเวอร์ โดเมน และ registry ก่อน รายการตรวจอยู่ใน [DEPLOYMENT.md](DEPLOYMENT.md)

ข้อมูลอยู่ในไฟล์ SQLite ใต้ `storage/` ต้องเก็บไว้ใน volume ถาวรและสำรองข้อมูลเอง

## ข้อจำกัดตอนนี้

- **ยังไม่ต่อธนาคาร:** บน production ต้องยืนยันยอดเองใน Rails console ก่อนรายการหมดอายุใน 15 นาที ด้วย `PaymentVerificationService.manual_confirm(transaction_id)`
- **คำทำนายยังไม่เฉพาะตัว:** รายเดือนได้ข้อความเดียวกันทุกคน รายสัปดาห์ต่างกันแค่หัวข้อ
- **ใช้แค่วันเกิด:** ระบบขอเวลาเกิด สถานที่เกิด และเบอร์โทร แต่สูตรยังไม่ได้ใช้
- **ยังส่งอีเมลไม่ได้:** production ยังไม่ได้ตั้งค่า SMTP
- **หน้าเติมเงินยังไม่มีสไตล์:** โค้ดใช้ class ของ Tailwind แต่ยังไม่ได้ติดตั้ง
- **ใบเสร็จ PDF ยังใช้ไม่ได้**

## เอกสารเพิ่มเติม

- [ระบบชำระเงิน](PAYMENT_SYSTEM.md) และ[วิธีทดสอบ](TESTING_GUIDE.md)
- [ตั้งค่า LINE Bot](LINE_BOT_SETUP.md) และ[ทำรูป Rich Menu](RICH_MENU_GUIDE.md)
- [เหตุผลที่แยก gem](docs/adr/0001-core-gem.md)

## สิทธิ์การใช้งาน

สงวนลิขสิทธิ์ (All rights reserved) โค้ดเปิดให้อ่านได้ แต่ห้ามนำไปใช้ ดัดแปลง หรือเผยแพร่ต่อโดยไม่ได้รับอนุญาตเป็นลายลักษณ์อักษรจากเจ้าของ repository
