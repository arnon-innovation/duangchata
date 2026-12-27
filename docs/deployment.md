# ขึ้น production

แอปเก็บข้อมูลใน SQLite จึงต้องใช้เซิร์ฟเวอร์ที่มีดิสก์ถาวร **ห้ามใช้บริการที่ล้างดิสก์ทุกครั้งที่ deploy เช่น Heroku** เพราะข้อมูลสมาชิกและเครดิตจะหาย

> ยังไม่เคยทดลอง deploy ตามขั้นตอนนี้บนเซิร์ฟเวอร์จริง

## ก่อน deploy

- [ ] แก้ [config/deploy.yml](../config/deploy.yml): `image`, `servers`, `proxy.host` และ `registry` ยังเป็นค่าตัวอย่าง
- [ ] เพิ่ม[ตัวแปรที่ต้องใช้](web-app.md#การตั้งค่า)ใน `env` ของ `config/deploy.yml` และค่าลับใน `.kamal/secrets` โดยอ่านจาก password manager ห้ามเขียนค่าจริงลงไฟล์
- [ ] แก้ `default_url_options` ใน [production.rb](../config/environments/production.rb) ที่ยังเป็น `example.com` และตั้งค่า SMTP ถ้าจะส่งอีเมล
- [ ] CI ผ่านครบ

## Deploy

ครั้งแรก:

```bash
bin/kamal setup
```

ครั้งต่อไป:

```bash
bin/kamal deploy
```

ฐานข้อมูลถูกสร้างและ migrate ให้เองตอนแอปเริ่มทำงาน

## หลัง deploy

- [ ] `https://<โดเมนของคุณ>/up` ตอบ 200
- [ ] สมัครสมาชิก เข้าสู่ระบบด้วย LINE และเปิดดวงได้
- [ ] กด Verify webhook ผ่าน ([ตั้งค่า LINE Bot](line-bot.md))
- [ ] หน้า `/payments` แสดงแพ็กเกจ และ QR เข้าบัญชีที่ถูกต้อง
- [ ] ตั้งการสำรอง volume `ounrak_fate_storage` และลองกู้คืนอย่างน้อยหนึ่งครั้ง

ดู log:

```bash
bin/kamal logs
```

ถอยกลับไปเวอร์ชันก่อน (ไม่ย้อน migration ให้):

```bash
bin/kamal rollback <version>
```
