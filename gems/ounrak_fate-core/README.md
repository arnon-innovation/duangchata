# ounrak_fate-core

สูตรดูดวงและข้อมูล QR PromptPay ของ Ounrak Fate ใช้ได้กับโปรเจกต์ Ruby 3.3 ขึ้นไป ไม่ต้องมี Rails หรือฐานข้อมูล

## ติดตั้ง

ยังไม่ได้เผยแพร่บน RubyGems ให้ติดตั้งจาก Git:

```ruby
# Gemfile
gem "ounrak_fate-core", git: "https://github.com/arnon-innovation/fate", glob: "gems/ounrak_fate-core/*.gemspec"
```

ถ้าไม่ได้ใช้ Bundler ให้เรียก `require "ounrak_fate/core"` เอง

## ดูดวง

```ruby
OunrakFate.daily(birth_date: Date.new(1990, 5, 1))
# => { date: "27/12/2026", life_path: 7, fortune_number: 7, luck_score: 70, lucky_color: "ม่วง", ... }

OunrakFate.weekly(birth_date: birth_date, on: Date.new(2026, 12, 27))
OunrakFate.monthly(birth_date: birth_date)
```

- คืนค่าเป็น Hash และไม่บันทึกอะไร
- ถ้าไม่ส่ง `on:` จะใช้วันนี้ตามเวลาไทย
- รับเฉพาะ `Date` หรือ `Time` ค่าอื่นจะได้ `ArgumentError`
- คำทำนายรายเดือน และรายสัปดาห์ยกเว้น `theme` ยังเป็นข้อความเดียวกันทุกคน

## PromptPay

```ruby
OunrakFate::PromptPay.payload(
  account: "0812345678",      # เบอร์มือถือ 10 หลัก, เลขผู้เสียภาษี 13 หลัก หรือ e-Wallet 15 หลัก
  amount: 100,
  reference: "PAY123",
  merchant_name: "My Shop"    # ตัวอักษร ASCII ไม่เกิน 25 ตัว
)
# => "000201010212..." นำไปวาดเป็น QR ด้วย gem เช่น rqrcode

OunrakFate::PromptPay.valid_account?("12345") # => false
```

gem นี้สร้างแค่ข้อความใน QR ไม่ได้ตรวจว่าเงินเข้าแล้วหรือยัง

## รันเทสต์

```bash
cd gems/ounrak_fate-core
bundle install
bundle exec rake test
```
