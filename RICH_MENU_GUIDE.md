# Rich Menu Image Guide

## ขนาดรูปภาพ

LINE Rich Menu รองรับขนาด:

- **2500 x 1686 pixels** (Full height - แนะนำ)
- **2500 x 843 pixels** (Half height)

## เลย์เอาต์ที่แนะนำ (2500 x 1686)

```
┌────────────────────────────────────────────────┐
│         Row 1 (843px height)                   │
├─────────────┬─────────────┬─────────────────────┤
│  ดูดวงวันนี้  │ ดูดวงสัปดาห์ │   ดูดวงเดือน      │
│  (0,0)      │  (833,0)    │    (1667,0)        │
│  833x843    │  834x843    │    833x843         │
│             │             │                     │
│   🔮        │    📆       │      📋            │
│             │             │                     │
├─────────────┼─────────────┼─────────────────────┤
│         Row 2 (843px height)                   │
├─────────────┼─────────────┼─────────────────────┤
│   ประวัติ    │  โปรไฟล์    │   เว็บไซต์          │
│  (0,843)    │  (833,843)  │   (1667,843)       │
│  833x843    │  834x843    │    833x843         │
│             │             │                     │
│   📜        │    👤       │      🌐            │
│             │             │                     │
└─────────────┴─────────────┴─────────────────────┘
```

## การสร้างรูปภาพ

### 1. ใช้ Figma (แนะนำ)

1. สร้าง Frame ขนาด 2500 x 1686 px
2. แบ่งพื้นที่เป็น Grid 3 columns x 2 rows
3. ออกแบบแต่ละปุ่มตาม layout ด้านบน
4. Export เป็น PNG

### 2. ใช้ Canva

1. สร้างออกแบบขนาด Custom (2500 x 1686 px)
2. เพิ่ม Grid 3x2
3. ใส่ไอคอนและข้อความในแต่ละช่อง
4. Download เป็น PNG

### 3. ใช้ Photoshop/GIMP

1. สร้างไฟล์ใหม่ 2500 x 1686 px
2. ใช้ Guide เพื่อแบ่งพื้นที่
3. ออกแบบในแต่ละ section
4. Save as PNG

## สีที่แนะนำ

### พื้นหลัง

- `#7B68EE` - สีม่วงอ่อน (ดูดวงวันนี้)
- `#4169E1` - สีน้ำเงิน (ดูดวงสัปดาห์)
- `#9370DB` - สีม่วงกลาง (ดูดวงเดือน)
- `#FFB6C1` - สีชมพูอ่อน (ประวัติ)
- `#87CEEB` - สีฟ้าอ่อน (โปรไฟล์)
- `#98FB98` - สีเขียวอ่อน (เว็บไซต์)

### ข้อความ

- `#FFFFFF` - ขาว (สำหรับข้อความบนพื้นเข้ม)
- `#333333` - เทาเข้ม (สำหรับข้อความบนพื้นอ่อน)

## ไอคอน

แนะนำใช้:

- Font Awesome
- Material Icons
- Noto Color Emoji
- หรือสร้างเองให้เข้ากับธีม

## Emoji สำหรับแต่ละปุ่ม

```
ดูดวงวันนี้:   🔮 🌟 ✨
ดูดวงสัปดาห์: 📆 🗓️ 📅
ดูดวงเดือน:   📋 📊 📈
ประวัติ:      📜 📚 📖
โปรไฟล์:     👤 👥 😊
เว็บไซต์:    🌐 🔗 🏠
```

## Template HTML สำหรับสร้างด่วน

```html
<!DOCTYPE html>
<html>
  <head>
    <style>
      * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
      }
      body {
        width: 2500px;
        height: 1686px;
        display: grid;
        grid-template-columns: 833px 834px 833px;
        grid-template-rows: 843px 843px;
        font-family: 'Noto Sans Thai', sans-serif;
      }
      .btn {
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        color: white;
        border: 2px solid rgba(255, 255, 255, 0.3);
      }
      .emoji {
        font-size: 120px;
        margin-bottom: 20px;
      }
      .text {
        font-size: 48px;
        font-weight: bold;
      }
      .btn1 {
        background: linear-gradient(135deg, #7b68ee 0%, #6a5acd 100%);
      }
      .btn2 {
        background: linear-gradient(135deg, #4169e1 0%, #4682b4 100%);
      }
      .btn3 {
        background: linear-gradient(135deg, #9370db 0%, #8a2be2 100%);
      }
      .btn4 {
        background: linear-gradient(135deg, #ffb6c1 0%, #ff69b4 100%);
      }
      .btn5 {
        background: linear-gradient(135deg, #87ceeb 0%, #4682b4 100%);
      }
      .btn6 {
        background: linear-gradient(135deg, #98fb98 0%, #32cd32 100%);
      }
    </style>
  </head>
  <body>
    <div class="btn btn1">
      <div class="emoji">🔮</div>
      <div class="text">ดูดวงวันนี้</div>
    </div>
    <div class="btn btn2">
      <div class="emoji">📆</div>
      <div class="text">ดูดวงสัปดาห์</div>
    </div>
    <div class="btn btn3">
      <div class="emoji">📋</div>
      <div class="text">ดูดวงเดือน</div>
    </div>
    <div class="btn btn4">
      <div class="emoji">📜</div>
      <div class="text">ประวัติ</div>
    </div>
    <div class="btn btn5">
      <div class="emoji">👤</div>
      <div class="text">โปรไฟล์</div>
    </div>
    <div class="btn btn6">
      <div class="emoji">🌐</div>
      <div class="text">เว็บไซต์</div>
    </div>
  </body>
</html>
```

### วิธีใช้ Template:

1. บันทึกเป็น `richmenu.html`
2. เปิดใน Chrome/Firefox
3. กด F12 > Console
4. รัน: `document.body.style.transform = 'scale(0.4)'` (เพื่อดูทั้งหน้า)
5. Screenshot หน้าจอด้วย Extension เช่น Full Page Screen Capture
6. บันทึกเป็น `public/line_richmenu.png`

## การติดตั้ง Rich Menu

```bash
# ทดสอบการเชื่อมต่อก่อน
rails line:test_connection

# สร้าง Rich Menu (ต้องมีรูป public/line_richmenu.png)
rails line:setup_rich_menu

# ดู Rich Menu ทั้งหมด
rails line:list_rich_menus

# ลบ Rich Menu ตาม ID
rails line:delete_rich_menu[RICH_MENU_ID]

# ลบ Rich Menu ทั้งหมด
rails line:delete_all_rich_menus
```

## ตัวอย่างรูป Rich Menu

สามารถสร้างแบบง่ายๆ ด้วย CSS Gradient และ Emoji โดยไม่ต้องใช้โปรแกรมออกแบบ

หรือใช้เครื่องมือออนไลน์:

- https://www.figma.com (ฟรี)
- https://www.canva.com (ฟรี)
- https://www.photopea.com (ฟรี, เหมือน Photoshop)

## Tips

1. ใช้สีสันสดใสเพื่อดึงดูดความสนใจ
2. ใช้ Gradient เพื่อความสวยงาม
3. ไอคอนควรชัดเจน ขนาดใหญ่พอ
4. ข้อความควรอ่านง่าย font size ไม่ต่ำกว่า 36px
5. เว้นระยะห่างระหว่างปุ่มด้วย border หรือ gap
6. ทดสอบบนมือถือจริงก่อน deploy
