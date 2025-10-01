# 🧪 คู่มือการทดสอบระบบชำระเงิน

## ✅ ผลการทดสอบอัตโนมัติ

```bash
# รันสคริปต์ทดสอบ
ruby test/payment_system_test.rb
```

**ผลลัพธ์:**
- ✅ แพ็คเกจ: 5 แพ็คเกจ
- ✅ การสร้างรายการชำระเงิน: สำเร็จ
- ✅ QR Code Generation: สำเร็จ
- ✅ การตรวจสอบสถานะ: ทำงาน
- ✅ การเติมเครดิต: อัตโนมัติ
- ✅ การหักเครดิต: ทำงานถูกต้อง
- ✅ ระบบหมดอายุ: ทำงาน

---

## 📱 การทดสอบผ่าน UI

### ขั้นตอนที่ 1: เริ่ม Server

```bash
cd /Users/arnonhongklay/Repositories/ounrak-fate
bin/rails server
```

เปิดเบราว์เซอร์: http://localhost:3000

### ขั้นตอนที่ 2: Login

**Option A: ใช้ Test User ที่สร้างจากสคริปต์**

```bash
# ใน Rails Console
bin/rails console

# เข้าสู่ระบบด้วย Test User
member = Member.find_by(uid: 'test_user_123')
# คัดลอก member.id
```

**Option B: สร้าง User ใหม่**

1. ไปที่ `/members/new`
2. สมัครสมาชิกใหม่
3. กรอกข้อมูลโปรไฟล์ให้ครบ

### ขั้นตอนที่ 3: ทดสอบหน้าเลือกแพ็คเกจ

📍 URL: http://localhost:3000/payments/new

**ควรเห็น:**
- 💰 เครดิตคงเหลือปัจจุบัน
- 📦 5 แพ็คเกจพร้อมราคา
- ✨ แสดงส่วนลด (ถ้ามี)
- 🎨 UI แบบ gradient สวยงาม

**ทดสอบ:**
1. ✅ คลิกปุ่ม "เลือกแพ็คเกจนี้" ที่แพ็คเกจใดก็ได้
2. ✅ ควร redirect ไปหน้าชำระเงิน

### ขั้นตอนที่ 4: ทดสอบหน้าชำระเงิน (QR Code)

📍 URL: http://localhost:3000/payments/:id

**ควรเห็น:**
- 💳 QR Code PromptPay ขนาดใหญ่
- ⏱️ Countdown timer แสดงเวลาคงเหลือ
- 💵 จำนวนเงินที่ต้องชำระ
- 📝 รายละเอียดรายการ
- 📱 คำแนะนำวิธีชำระเงิน
- 🔄 ปุ่ม "ตรวจสอบสถานะ"

**ทดสอบ:**
1. ✅ Countdown timer ทำงาน (นับถอยหลัง)
2. ✅ QR Code แสดงผลชัดเจน
3. ✅ คลิกปุ่ม "ตรวจสอบสถานะ" → แสดง loading

**Mock Payment (Development):**
1. รอ **30 วินาที** (ระบบจะ auto-mark เป็น paid)
2. หน้าจอจะ auto-refresh → แสดงข้อความ "ชำระเงินสำเร็จ"

### ขั้นตอนที่ 5: ทดสอบการเติมเครดิต

**หลังชำระเงินสำเร็จ:**
- ✅ แสดงข้อความ "ชำระเงินสำเร็จ!"
- ✅ แสดงจำนวนเครดิตที่ได้รับ
- ✅ มีปุ่ม "เริ่มดูดวง"
- ✅ มีปุ่ม "ดูประวัติการทำรายการ"

**ตรวจสอบเครดิต:**
1. ไปที่ `/profile`
2. ✅ ควรเห็นเครดิตเพิ่มขึ้น

### ขั้นตอนที่ 6: ทดสอบการดูดวง (หักเครดิต)

📍 URL: http://localhost:3000/fortune_readings/daily

**ก่อนดูดวง:**
- เครดิตคงเหลือ: X

**หลังดูดวง:**
- เครดิตคงเหลือ: X - 1 ✅

**ทดสอบ:**
1. ✅ ดูดวงรายวัน → หัก 1 เครดิต
2. ✅ ดูดวงรายสัปดาห์ → หัก 2 เครดิต
3. ✅ ดูดวงรายเดือน → หัก 3 เครดิต
4. ✅ ถ้าเครดิตไม่พอ → redirect ไป `/payments/new`

### ขั้นตอนที่ 7: ทดสอบประวัติการทำรายการ

📍 URL: http://localhost:3000/payments

**ควรเห็น:**
- 📊 เครดิตคงเหลือ
- 📜 รายการทั้งหมด (ล่าสุด 20 รายการ)
- 🏷️ Status badge สี:
  - 🟢 เขียว = ชำระแล้ว
  - 🟡 เหลือง = รอชำระ
  - ⚪ เทา = หมดอายุ
  - 🔴 แดง = ยกเลิก

**ทดสอบ:**
1. ✅ แสดงรายการถูกต้อง
2. ✅ สถานะถูกต้อง
3. ✅ สามารถคลิก "ชำระเงิน" ในรายการที่รอชำระ

---

## 🔬 การทดสอบ Edge Cases

### Test Case 1: เครดิตไม่พอ

```bash
# Rails Console
member = Member.first
member.update!(credits: 0)
```

ทดสอบ:
1. ไปที่ `/fortune_readings/daily`
2. ✅ ควร redirect ไป `/payments/new`
3. ✅ แสดงข้อความ "เครดิตไม่เพียงพอ"

### Test Case 2: รายการหมดอายุ

```bash
# Rails Console
transaction = Transaction.last
transaction.update!(expires_at: 1.minute.ago)
```

ทดสอบ:
1. ไปที่ `/payments/#{transaction.id}`
2. ✅ แสดงข้อความ "หมดเวลาชำระเงิน"
3. ✅ มีปุ่ม "กลับไปเลือกแพ็คเกจ"

### Test Case 3: Manual Mark as Paid

```bash
# Rails Console
transaction = Transaction.pending.first
transaction.mark_as_paid!

# ตรวจสอบ
transaction.status  # => "paid"
transaction.member.credits  # ควรเพิ่มขึ้น
```

### Test Case 4: PromptPay QR Data

```bash
# Rails Console
transaction = Transaction.first
puts transaction.promptpay_qr_data

# ควรเริ่มด้วย: 00020101021229370016A000000677...
```

---

## 📊 Dashboard Testing (Rails Console)

```ruby
# เปิด Rails Console
bin/rails console

# ดูแพ็คเกจทั้งหมด
Package.active.ordered.each do |p|
  puts "#{p.name}: #{p.credits} credits @ ฿#{p.price}"
end

# ดูรายการทั้งหมด
Transaction.recent.limit(10).each do |t|
  puts "#{t.reference_number}: #{t.status} - ฿#{t.amount}"
end

# ดูสถิติ
puts "Total Transactions: #{Transaction.count}"
puts "Paid: #{Transaction.paid.count}"
puts "Pending: #{Transaction.pending.count}"
puts "Expired: #{Transaction.expired.count}"

# ดู Member Credits
Member.all.each do |m|
  puts "#{m.name}: #{m.credits} credits"
end
```

---

## 🐛 Troubleshooting

### ปัญหา: QR Code ไม่แสดง

**แก้ไข:**
1. ตรวจสอบ `PROMPTPAY_ID` environment variable
2. ตรวจสอบ transaction.promptpay_qr_data

```bash
# Rails Console
transaction = Transaction.last
puts transaction.promptpay_qr_data.present?  # ควรเป็น true
```

### ปัญหา: เครดิตไม่เพิ่มหลังชำระเงิน

**แก้ไข:**
```bash
# Rails Console
transaction = Transaction.find(id)
transaction.mark_as_paid!
transaction.member.reload.credits  # ตรวจสอบ
```

### ปัญหา: Countdown ไม่ทำงาน

**แก้ไข:**
- ตรวจสอบ JavaScript console (F12)
- ตรวจสอบ network requests (F12 > Network)
- ตรวจสอบว่า `/payments/:id/check_status` return JSON

---

## ✅ Checklist การทดสอบ

- [ ] เริ่ม server ได้
- [ ] Login ได้
- [ ] เลือกแพ็คเกจได้
- [ ] สร้างรายการชำระเงินได้
- [ ] QR Code แสดงผล
- [ ] Countdown timer ทำงาน
- [ ] Auto-check status ทำงาน
- [ ] Mock payment หลัง 30 วินาที
- [ ] เครดิตเพิ่มอัตโนมัติ
- [ ] การดูดวงหักเครดิต
- [ ] ประวัติรายการแสดงผล
- [ ] รายการหมดอายุทำงาน
- [ ] Error handling ทำงาน

---

## 📈 Performance Testing

```bash
# ทดสอบการสร้างรายการจำนวนมาก
bin/rails console

member = Member.first
package = Package.first

100.times do
  member.transactions.create!(
    amount: package.price,
    credits: package.credits
  )
end

# วัดเวลา
require 'benchmark'

Benchmark.measure do
  1000.times { Transaction.pending.count }
end
```

---

## 🎉 Success Criteria

✅ **UI/UX:**
- หน้าจอสวยงาม responsive
- UX flow ราบรื่น
- Loading states ชัดเจน

✅ **Functionality:**
- ทุก feature ทำงานถูกต้อง
- Error handling ครบถ้วน
- Data consistency

✅ **Performance:**
- Response time < 200ms
- Auto-refresh ไม่ช้า
- Database queries optimized

---

**Next Steps:**
1. ทดสอบกับ Production Bank API
2. เพิ่ม Email notification
3. เพิ่ม LINE notification
4. สร้าง Admin dashboard
