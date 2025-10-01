# LINE Bot Setup Guide

## 1. สร้าง LINE Messaging API Channel

1. ไปที่ [LINE Developers Console](https://developers.line.biz/console/)
2. สร้าง Provider ใหม่ หรือเลือก Provider ที่มีอยู่
3. สร้าง Channel ใหม่:
   - เลือก **Messaging API**
   - กรอกข้อมูล Channel
4. ไปที่แท็บ **Messaging API**
5. เปิดการใช้งาน Webhook:
   - คลิก **Edit** ที่ Webhook settings
   - ตั้ง Webhook URL: `https://your-domain.com/line/webhook`
   - เปิด **Use webhook** = ON
   - ปิด **Auto-reply messages** = OFF (ถ้าต้องการควบคุมเอง)
6. คัดลอก credentials:
   - **Channel Secret** (อยู่ที่แท็บ Basic settings)
   - **Channel Access Token** (อยู่ที่แท็บ Messaging API, กด Issue ถ้ายังไม่มี)

## 2. ตั้งค่า Environment Variables

เพิ่มตัวแปรใน `.env` หรือ environment ของ production:

```bash
# LINE Messaging API Credentials
LINE_MESSAGING_CHANNEL_SECRET=your_channel_secret_here
LINE_MESSAGING_CHANNEL_TOKEN=your_channel_access_token_here

# Application URL (สำหรับลิงก์ในข้อความ)
APP_URL=https://your-domain.com
```

**หมายเหตุ:** ตัวแปรนี้แยกจาก LINE Login Credentials ที่มีอยู่แล้ว:

- `LINE_CHANNEL_ID` และ `LINE_CHANNEL_SECRET` ใช้สำหรับ LINE Login (OpenID Connect)
- `LINE_MESSAGING_CHANNEL_SECRET` และ `LINE_MESSAGING_CHANNEL_TOKEN` ใช้สำหรับ LINE Bot (Messaging API)

## 3. Deploy Application

Deploy แอปพลิเคชันไปยัง production server (Heroku, Railway, etc.)

**สำคัญ:** Webhook URL ต้องเป็น HTTPS และเข้าถึงได้จาก internet

## 4. ทดสอบ Webhook

ใน LINE Developers Console:

1. ไปที่ **Messaging API** tab
2. กด **Verify** ที่ Webhook URL
3. ควรได้รับ status 200 OK

## 5. เพิ่มเพื่อนและทดสอบ

1. สแกน QR Code ของ LINE Official Account
2. เพิ่มเป็นเพื่อน
3. ส่งข้อความ "ดูดวงวันนี้" เพื่อทดสอบ

## คำสั่งที่ Bot รองรับ

### คำสั่งหลัก:

- **ดูดวงวันนี้** - ดูดวงรายวัน
- **ดูดวงสัปดาห์** - ดูดวงรายสัปดาห์
- **ดูดวงเดือน** - ดูดวงรายเดือน
- **ประวัติ** - ดูประวัติการดูดวง
- **โปรไฟล์** - ดูข้อมูลโปรไฟล์

### คำสั่งภาษาอังกฤษ (สำรอง):

- **daily** - Daily fortune
- **weekly** - Weekly fortune
- **monthly** - Monthly fortune
- **history** - Fortune history
- **profile** - User profile

## ข้อกำหนด

### ผู้ใช้ต้อง:

1. ✅ Login ผ่านเว็บไซต์ด้วย LINE Account
2. ✅ กรอกข้อมูลโปรไฟล์ให้ครบ:
   - วันเกิด
   - เวลาเกิด
   - สถานที่เกิด
   - เบอร์โทรศัพท์

หากข้อมูลไม่ครบ Bot จะแจ้งเตือนให้ไปกรอกข้อมูลที่เว็บไซต์

## ตัวอย่างข้อความ

### เมื่อผู้ใช้ยังไม่ได้ลงทะเบียน:

```
👋 สวัสดีค่ะ!

คุณยังไม่ได้ลงทะเบียนในระบบ
กรุณา Login ผ่านเว็บไซต์ก่อนนะคะ

🔗 https://your-domain.com
```

### เมื่อข้อมูลโปรไฟล์ไม่ครบ:

```
⚠️ ข้อมูลโปรไฟล์ยังไม่ครบถ้วน

กรุณากรอกข้อมูล:
• วันเกิด
• เวลาเกิด
• สถานที่เกิด
• เบอร์โทร

เพื่อดูดวงได้อย่างแม่นยำค่ะ

🔗 แก้ไขโปรไฟล์: https://your-domain.com/profile/edit
```

### ผลการดูดวงรายวัน:

Bot จะส่ง **Flex Message** พร้อมข้อมูล:

- 🔮 ดวงความโชคดี (0-100%)
- 🎨 สีมงคล
- 🧭 ทิศมงคล
- 📋 พยากรณ์
- 💡 คำแนะนำ

## Troubleshooting

### Webhook ไม่ทำงาน

1. ตรวจสอบว่า URL เป็น HTTPS
2. ตรวจสอบ Environment Variables
3. ดู logs ใน production server

### Bot ไม่ตอบกลับ

1. ตรวจสอบว่า `LINE_MESSAGING_CHANNEL_TOKEN` ถูกต้อง
2. ตรวจสอบว่า Auto-reply ถูกปิด
3. ตรวจสอบว่า Webhook ถูกเปิดใช้งาน

### ข้อความ Error

1. ตรวจสอบว่า `LINE_MESSAGING_CHANNEL_SECRET` ตรงกับ Channel
2. ตรวจสอบ signature validation

## Production Checklist

- [ ] LINE Messaging API Channel สร้างเรียบร้อย
- [ ] Environment Variables ตั้งค่าครบถ้วน
- [ ] Webhook URL ตั้งค่าใน LINE Developers
- [ ] Webhook Verification ผ่าน
- [ ] ทดสอบการส่งข้อความ
- [ ] Auto-reply ปิดแล้ว
- [ ] HTTPS ใช้งานได้
- [ ] Database พร้อมใช้งาน
- [ ] FortuneCalculator ทำงานปกติ
- [ ] Rich Menu สร้างและติดตั้งแล้ว (Optional)

## Rich Menu Setup (Optional)

Rich Menu คือเมนูด้านล่างของ LINE Chat ที่ช่วยให้ผู้ใช้เข้าถึงคำสั่งได้ง่ายขึ้น

### สร้างรูป Rich Menu

1. ดูรายละเอียดการสร้างรูปใน `RICH_MENU_GUIDE.md`
2. สร้างรูปขนาด 2500x1686 pixels
3. บันทึกเป็น `public/line_richmenu.png`

### ติดตั้ง Rich Menu

```bash
# ทดสอบการเชื่อมต่อ
rails line:test_connection

# สร้างและติดตั้ง Rich Menu
rails line:setup_rich_menu

# ดู Rich Menu ที่มีอยู่
rails line:list_rich_menus

# ลบ Rich Menu
rails line:delete_rich_menu[RICH_MENU_ID]
```

## Quick Reply Buttons

Bot จะส่ง Quick Reply Buttons ให้ผู้ใช้เลือกคำสั่งได้ง่ายขึ้น:

- 🔮 ดูดวงวันนี้
- 📆 ดูดวงสัปดาห์
- 📋 ดูดวงเดือน
- 📜 ประวัติ
- 👤 โปรไฟล์

Buttons จะปรากฏเมื่อ:

- เพิ่งเพิ่มเป็นเพื่อน (Follow event)
- พิมพ์คำสั่งที่ไม่รู้จัก
- พิมพ์ "เมนู" หรือ "help"

## Advanced Features

### 1. Flex Messages

Bot ใช้ Flex Messages สำหรับแสดงผลการดูดวงแบบสวยงาม:

- ✅ Daily Fortune - การ์ดแสดงผลพร้อม gradient
- ✅ Weekly Fortune - การ์ดแสดงธีม, โอกาส, ความท้าทาย
- ✅ Monthly Fortune - การ์ดแสดง 5 ด้าน (การงาน, ความรัก, สุขภาพ, การเงิน, ภาพรวม)

### 2. Message Types

- **Text Messages**: ข้อความธรรมดา
- **Flex Messages**: การ์ดแบบ rich content
- **Quick Reply**: ปุ่มตอบกลับด่วน

### 3. Event Handling

- **Message Event**: จัดการข้อความจากผู้ใช้
- **Follow Event**: ต้อนรับสมาชิกใหม่
- **Unfollow Event**: บันทึก log เมื่อ unfollow

## Testing Locally with ngrok

หากต้องการทดสอบ Webhook บนเครื่อง local:

```bash
# 1. ติดตั้ง ngrok
brew install ngrok

# 2. รัน Rails server
bin/rails server -p 3000

# 3. เปิด ngrok tunnel
ngrok http 3000

# 4. คัดลอก HTTPS URL จาก ngrok (เช่น https://abc123.ngrok.io)
# 5. ตั้งค่า Webhook URL ใน LINE Developers: https://abc123.ngrok.io/line/webhook
```

**หมายเหตุ:** URL ของ ngrok จะเปลี่ยนทุกครั้งที่รัน ให้อัพเดทใน LINE Developers ทุกครั้ง
