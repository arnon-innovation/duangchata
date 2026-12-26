# 💳 Payment System Documentation

## Overview

ระบบชำระเงินแบบ PromptPay QR Code พร้อมระบบ Credits สำหรับการดูดวง

## Features

### ✅ Implemented

- **Package System** - แพ็คเกจเติมเครดิตหลายระดับ
- **PromptPay QR Code** - สร้าง QR Code สำหรับรับชำระเงิน
- **Transaction Management** - จัดการรายการชำระเงิน
- **Auto-verification** - ตรวจสอบสถานะการชำระเงินอัตโนมัติ
- **Credits System** - ระบบเครดิตสำหรับดูดวง
- **Expiration System** - รายการหมดอายุอัตโนมัติ (15 นาที)

## Database Schema

### Tables

#### `packages`

แพ็คเกจเติมเครดิต

| Column      | Type          | Description          |
| ----------- | ------------- | -------------------- |
| name        | string        | ชื่อแพ็คเกจ          |
| credits     | integer       | จำนวนเครดิตที่ได้รับ |
| price       | decimal(10,2) | ราคา (บาท)           |
| description | text          | รายละเอียด           |
| active      | boolean       | สถานะใช้งาน          |
| position    | integer       | ลำดับการแสดงผล       |

#### `transactions`

รายการชำระเงิน

| Column            | Type          | Description                            |
| ----------------- | ------------- | -------------------------------------- |
| member_id         | references    | ผู้ใช้                                 |
| amount            | decimal(10,2) | จำนวนเงิน                              |
| credits           | integer       | เครดิตที่จะได้รับ                      |
| status            | string        | สถานะ (pending/paid/expired/cancelled) |
| payment_method    | string        | วิธีชำระเงิน (promptpay)               |
| promptpay_qr_data | text          | ข้อมูล QR Code                         |
| reference_number  | string        | เลขที่อ้างอิง                          |
| paid_at           | datetime      | เวลาที่ชำระเงิน                        |
| expires_at        | datetime      | เวลาหมดอายุ                            |

#### `members` (Updated)

เพิ่มคอลัมน์ `credits` สำหรับเก็บเครดิตคงเหลือ

## Flow Diagram

```
┌─────────────────┐
│ 1. Select       │
│    Package      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 2. Generate     │
│    QR Code      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 3. User Scans   │
│    & Pays       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 4. Auto Check   │
│    Status       │ (Every 5 sec)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 5. Payment      │
│    Verified     │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 6. Add Credits  │
│    to Member    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 7. Ready to     │
│    Use Service  │
└─────────────────┘
```

## Credit Costs

| Service         | Credits | Description     |
| --------------- | ------- | --------------- |
| Daily Fortune   | 1       | ดูดวงรายวัน     |
| Weekly Fortune  | 2       | ดูดวงรายสัปดาห์ |
| Monthly Fortune | 3       | ดูดวงรายเดือน   |

เปิดดวงเดิมซ้ำในวัน สัปดาห์ หรือเดือนเดียวกันไม่หักเครดิตเพิ่ม โดยนับตามเวลาไทย

## Packages

### Default Packages

1. **แพ็คเกจเริ่มต้น** - 5 credits @ ฿49
2. **แพ็คเกจยอดนิยม** - 15 credits @ ฿129 (ประหยัด 14%)
3. **แพ็คเกจประหยัด** - 30 credits @ ฿239 (ประหยัด 20%)
4. **แพ็คเกจพรีเมียม** - 50 credits @ ฿349 (ประหยัด 30%)
5. **แพ็คเกจเดลักซ์** - 100 credits @ ฿599 (ประหยัด 40%)

## PromptPay Integration

### QR Code Generation

ใช้มาตรฐาน **EMVCo** สำหรับสร้าง QR Code:

```ruby
# Generate QR Code
# บัญชีผู้รับเงินอ่านจาก ENV["PROMPTPAY_ID"]
generator = PromptpayQrGenerator.new(transaction.amount, transaction.reference_number)
qr_data = generator.generate_qr_data
```

### PromptPay ID Format

- **เบอร์โทรศัพท์**: 10 หลัก (เช่น 0812345678)
- **Tax ID**: 13 หลัก
- **e-Wallet ID**: 15 หลัก

ใน production ต้องตั้ง `PROMPTPAY_ID` ให้ถูกรูปแบบ ไม่เช่นนั้นระบบจะปิดการชำระเงิน

### QR Code Display

สร้างรูป PNG ในแอปด้วย gem `rqrcode` (`generate_qr_code_base64`)

## Payment Verification

### Mock Mode (Development)

ในโหมด development ระบบจะ mock การตรวจสอบ:

- หลัง 2 นาที → สุ่มสำเร็จ 80% ต่อการตรวจแต่ละครั้ง

ใน production การตรวจจะตอบว่ายังไม่ชำระเสมอ จนกว่าจะเชื่อมต่อธนาคารหรือ payment gateway จริง
ระหว่างนี้ยืนยันเองได้ด้วย `PaymentVerificationService.manual_confirm(transaction_id)` ก่อนรายการหมดอายุ

### Production Integration

สำหรับ production ต้องเชื่อมต่อกับ:

#### Option 1: Bank API

- **SCB Easy App API**
- **KBank API**
- **Bangkok Bank API**

#### Option 2: Payment Gateway

- **2C2P**
- **Omise**
- **GB Prime Pay**

### Auto-check System

- ตรวจสอบทุก **10 วินาที** ผ่าน AJAX
- หมดเวลา **15 นาที** → สถานะ expired
- เมื่อจ่ายสำเร็จ → เติมเครดิตอัตโนมัติ

## API Endpoints

### Payments

```
GET  /payments           - เลือกแพ็กเกจและดูรายการล่าสุด
GET  /payments/history   - ประวัติการทำรายการทั้งหมด
GET  /payments/new       - เลือกแพ็คเกจ
POST /payments           - สร้างรายการชำระเงิน
GET  /payments/:id       - หน้าแสดง QR Code
GET  /payments/:id/check_status - ตรวจสอบสถานะ (JSON)
PATCH /payments/:id/cancel - ยกเลิกรายการ
```

## Configuration

### Environment Variables

```bash
# PromptPay ID (เบอร์โทร หรือ Tax ID)
PROMPTPAY_ID=0812345678

# Bank API (Optional - for production)
SCB_API_KEY=your_scb_api_key
SCB_API_SECRET=your_scb_api_secret

# Payment Gateway (Optional)
OMISE_PUBLIC_KEY=your_omise_public_key
OMISE_SECRET_KEY=your_omise_secret_key
```

## Usage Examples

### 1. User selects package

```ruby
# GET /payments/new
@packages = Package.active.by_position
```

### 2. Create transaction

```ruby
# POST /payments
package = Package.find(params[:package_id])
transaction = current_member.transactions.create!(
  package: package,
  amount: package.price,
  credits: package.credits
)
```

### 3. Generate QR Code

```ruby
generator = PromptpayQrGenerator.new(transaction.amount, transaction.reference_number)
transaction.update!(promptpay_qr_data: generator.generate_qr_data.to_json)
```

### 4. Check status

```ruby
# GET /payments/:id/check_status.json
PaymentVerificationService.new(transaction).check_payment_status  # => true เมื่อเพิ่งยืนยันสำเร็จ
```

### 5. Mark as paid

```ruby
transaction.confirm_payment!
# -> Automatically adds credits to member
```

## Frontend Features

### Auto-refresh Status

```javascript
// app/javascript/controllers/payment_status_controller.js
// ตรวจทุก 10 วินาที และหยุดเองเมื่อออกจากหน้า
```

### Countdown Timer

- แสดงเวลาคงเหลือแบบ real-time
- หมดเวลา → แสดงสถานะ "หมดอายุ" และหยุดตรวจสอบ

### Responsive Design

- Mobile-first design
- QR Code responsive
- Package cards grid layout

## Security Considerations

### Transaction Security

- ✅ Unique reference number
- ✅ CSRF protection
- ✅ Member authentication required
- ✅ Transaction ownership validation

### Credit Security

- ✅ Credits updated only when paid
- ✅ Atomic operations (increment!)
- ✅ Transaction records for audit

## Future Enhancements

### Short-term

- [ ] Email notification on successful payment
- [ ] LINE notification on credit added
- [ ] Transaction receipt (PDF)
- [ ] Refund system

### Mid-term

- [ ] Real bank API integration
- [ ] Webhook from payment gateway
- [ ] Credit expiration system
- [ ] Subscription packages

### Long-term

- [ ] Multiple payment methods (Credit card, Mobile banking)
- [ ] International payments
- [ ] Gift credits
- [ ] Referral rewards

## Troubleshooting

### QR Code not generating

```ruby
# Check PromptPay ID format
PROMPTPAY_ID=0812345678  # 10 digits
```

### Credits not added after payment

```ruby
# Check transaction callback
transaction.confirm_payment!

# Manually add credits
member.increment!(:credits, amount)
```

### Transaction expired too quickly

```ruby
# Adjust expiration time in Transaction model
self.expires_at ||= 30.minutes.from_now  # Change from 15 to 30
```

## Testing

### Test Packages

```bash
rails db:seed
```

### Test Payment Flow

1. Go to `/payments/new`
2. Select a package
3. View QR Code page
4. Wait 2 minutes (development mode)
5. Auto-refresh → Credits added

### Manual Testing

```ruby
# Rails console
member = Member.first
transaction = member.transactions.create!(
  amount: 49.00,
  credits: 5
)

# Mark as paid
transaction.confirm_payment!

# Check credits
member.reload.credits  # Should increase by 5
```

## Support

For issues or questions:

- Check logs: `tail -f log/development.log`
- Rails console: `bin/rails console`
- Database: `bin/rails dbconsole`

---

**Version**: 1.0
**Last Updated**: October 2025
