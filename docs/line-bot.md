# ตั้งค่า LINE Bot

คำสั่งที่บอทตอบได้อยู่ใน[คู่มือเว็บ](web-app.md#line-bot)

## 1. สร้าง channel

1. เปิด [LINE Developers Console](https://developers.line.biz/console/) แล้วสร้าง channel แบบ **Messaging API**
2. ตั้ง Webhook URL เป็น `https://<โดเมนของคุณ>/line/webhook` แล้วเปิด **Use webhook**
3. ปิด **Auto-reply messages** ไม่เช่นนั้นสมาชิกจะได้คำตอบซ้อนกัน

## 2. ใส่ค่าลับ

| ตัวแปร | อยู่ที่ไหนใน console |
|---|---|
| `LINE_MESSAGING_CHANNEL_SECRET` | แท็บ Basic settings |
| `LINE_MESSAGING_CHANNEL_TOKEN` | แท็บ Messaging API กด Issue |
| `APP_URL` | ที่อยู่เว็บของคุณ ใช้ทำลิงก์ในข้อความ |

ค่าชุดนี้เป็นคนละชุดกับ `LINE_CHANNEL_ID` และ `LINE_CHANNEL_SECRET` ซึ่งใช้กับ LINE Login ถ้าต้องการให้บอทจำสมาชิกที่เข้าสู่ระบบด้วย LINE ได้ ทั้งสอง channel ต้องอยู่ใต้ Provider เดียวกัน

## 3. ตรวจ

```bash
bin/rails line:test_connection
```

จากนั้นกด **Verify** ที่ Webhook URL แล้วเพิ่มบอทเป็นเพื่อนและพิมพ์ `ดูดวงวันนี้`

## Rich Menu

เมนู 6 ปุ่มใต้ห้องแชต พื้นที่กดกำหนดไว้ใน [line_rich_menu.rb](../app/services/line_rich_menu.rb) และหน้าตาอยู่ใน [richmenu_template.html](../public/richmenu_template.html) ถ้าสลับปุ่มต้องแก้ทั้งสองไฟล์

สร้างรูป (ต้องมี Chrome) จะได้ `public/line_richmenu.png` ขนาด 2500 x 1686:

```bash
bin/generate_richmenu
```

ติดตั้งเป็นเมนูหลัก:

```bash
bin/rails line:setup_rich_menu
```

ดูและลบเมนูได้ด้วย `line:list_rich_menus`, `line:delete_rich_menu[ID]` และ `line:delete_all_rich_menus`

## บอทไม่ตอบ

| อาการ | ตรวจอะไร |
|---|---|
| Verify ได้ 400 | `LINE_MESSAGING_CHANNEL_SECRET` ไม่ตรงกับ channel |
| Verify ได้ 503 | ยังไม่ได้ตั้ง `LINE_MESSAGING_CHANNEL_SECRET` |
| Verify ผ่านแต่บอทเงียบ | ค้น `LINE reply failed` ใน log มักเป็นเพราะ `LINE_MESSAGING_CHANNEL_TOKEN` ผิด |
| บอทบอกว่ายังไม่ได้ลงทะเบียน | สมาชิกต้องเข้าสู่ระบบบนเว็บด้วย LINE ก่อน |
