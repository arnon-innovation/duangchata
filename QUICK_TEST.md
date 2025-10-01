# 🎯 Quick Test Instructions

ขั้นตอนการทดสอบระบบ Payment แบบรวดเร็ว

## 🚀 Start Testing (5 นาที)

### 1. เตรียมระบบ
```bash
# ติดตั้งและเตรียมข้อมูล
bundle install
rails db:migrate  
rails db:seed
rails server
```

### 2. ทดสอบ Web Interface

**เปิดเบราว์เซอร์:** `http://localhost:3000/payments`

**ตรวจสอบ:**
- ✅ แสดงแพ็กเกจ 3 แพ็กเกจ
- ✅ กรอกจำนวนเงินกำหนดเอง (50-10,000)
- ✅ กดปุ่ม "ชำระเงิน"
- ✅ แสดง QR Code
- ✅ มี countdown timer 15 นาที
- ✅ รอ 2+ นาที → auto-confirm (development)

### 3. ทดสอบ LINE Bot

**ส่งข้อความ:**
```
เครดิต        → แสดงยอดเครดิต
เติมเครดิต    → ข้อมูลการชำระเงิน
ดูดวงวันนี้    → ใช้ 1 เครดิต
ดูดวงสัปดาห์นี้ → ใช้ 2 เครดิต
ดูดวงเดือนนี้   → ใช้ 3 เครดิต
```

**ตรวจสอบ:**
- ✅ ตอบกลับทุกคำสั่ง
- ✅ หักเครดิตเมื่อดูดวง
- ✅ แจ้งเตือนเมื่อเครดิตไม่พอ

### 4. ทดสอบ Database

```bash
rails console
```

```ruby
# ตรวจสอบข้อมูล
Package.count                 # ควรได้ 3
Transaction.pending.count     # ดูรายการค้างชำระ
Member.first.credits         # ตรวจสอบเครดิต

# ทดสอบการทำงาน
member = Member.first
member.has_credits?(1)        # true/false
member.deduct_credits!(1)     # ลองหักเครดิต

# ทดสอบ QR Code
generator = PromptpayQrGenerator.new(100, "TEST123")
qr_code = generator.generate_qr_code_base64
puts qr_code.length > 0       # ควรได้ true
```

## ✅ Expected Results

### Payment Flow Success
1. **Package Selection** → เลือกแพ็กเกจ/กรอกจำนวน
2. **QR Generation** → แสดง QR Code + countdown
3. **Auto Verification** → รอ 2+ นาที ใน development
4. **Credit Addition** → เครดิตเพิ่มอัตโนมัติ
5. **Notification** → แจ้งเตือนผ่าน LINE (ถ้าต่อ)

### LINE Bot Success
- 📱 ตอบคำสั่งทุกแบบ
- 💰 แสดงยอดเครดิตถูกต้อง
- 🔮 ดูดวงได้เมื่อมีเครดิต
- ⚠️ แจ้งเมื่อเครดิตไม่พอ

## 🐛 Common Issues

### QR Code ไม่แสดง
```bash
# ตรวจสอบ gem
bundle list | grep rqrcode

# ตรวจสอบ ENV
echo $PROMPTPAY_ID
```

### Payment ไม่ confirm
```ruby
# Force confirm (development)
Transaction.pending.last.confirm_payment!
```

### Credits ไม่เพิ่ม
```ruby
# Check manually
member = Member.first
member.increment!(:credits, 100)
```

### LINE Bot ไม่ตอบ
```bash
# ตรวจสอบ logs
tail -f log/development.log

# ตรวจสอบ webhook
curl -I http://localhost:3000/line_webhook
```

## 🎉 Success Criteria

**✅ ระบบพร้อมใช้งานเมื่อ:**
- Web interface ทำงานครบทุกขั้นตอน
- QR Code สร้างได้ไม่มี error
- Payment verification ทำงาน (รอ 2+ นาทีใน dev)
- Credits เพิ่ม/ลดถูกต้อง
- LINE Bot ตอบคำสั่งทุกแบบ
- ไม่มี error ใน console/log

**🚀 Production Ready:**
- ตั้งค่า PROMPTPAY_ID จริง
- เชื่อมต่อ Bank API จริง
- ตั้งค่า webhook สำหรับ LINE
- ปรับ SSL certificate

---

**⏱️ Total Testing Time: ~5 minutes**  
**🎯 Success Rate: Should be 100%**