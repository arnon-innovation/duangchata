# ADR 0001: แยกสูตรดูดวงและ PromptPay เป็น gem

- สถานะ: อนุมัติ เฉพาะ gem แกนกลาง
- วันที่: 27 ธันวาคม 2026

## บริบท

ระบบอื่นต้องการใช้สูตรดูดวงและ QR PromptPay แต่โค้ดเดิมผูกกับตาราง `Member` และ `FortuneReading` และค่า config ของแอปนี้

## การตัดสินใจ

- สร้าง `ounrak_fate-core` ที่ `gems/ounrak_fate-core` เป็น Ruby ล้วน ไม่มี dependency และไม่แตะฐานข้อมูล
- เก็บไว้ใน repo เดิม แอป fate เรียกใช้ผ่าน `path:` จึงมีสูตรอยู่ที่เดียว
- `FortuneCalculator` เหลือหน้าที่บันทึกผล และ `PromptpayQrGenerator` เหลือหน้าที่อ่าน `PROMPTPAY_ID` และวาดรูป QR

## ผลที่ตามมา

- แก้คำทำนายใน gem แล้วทุกระบบที่อัปเดตเวอร์ชันจะได้ข้อความใหม่
- Docker และ CI ต้องมีโฟลเดอร์ `gems/` ก่อนรัน `bundle install`

## ยังไม่ได้ตัดสินใจ

- Rails engine สำหรับหน้าเว็บ เครดิต ชำระเงิน และ LINE Bot
- HTTP API สำหรับระบบที่ไม่ใช่ Ruby
- การเผยแพร่บน RubyGems (ตอนนี้ gemspec ปิด `gem push` ไว้)
