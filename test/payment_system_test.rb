#!/usr/bin/env ruby
# Payment System Test Script

require_relative "../config/environment"

puts "🧪 ทดสอบระบบชำระเงิน"
puts "=" * 50

# 1. Check Packages
puts "\n1️⃣ ตรวจสอบแพ็คเกจ:"
packages = Package.active.ordered
if packages.any?
  packages.each do |package|
    puts "  ✓ #{package.name}: #{package.credits} เครดิต @ ฿#{package.price}"
    puts "    ส่วนลด: #{package.discount_percentage}%" if package.discount_percentage > 0
  end
  puts "  ✅ พบ #{packages.count} แพ็คเกจ"
else
  puts "  ❌ ไม่พบแพ็คเกจ - รัน: rails db:seed"
  exit 1
end

# 2. Create Test Member
puts "\n2️⃣ สร้างผู้ใช้ทดสอบ:"
member = Member.find_or_create_by!(
  provider: "line",
  uid: "test_user_123"
) do |m|
  m.name = "Test User"
  m.email = "test@example.com"
  m.birth_date = Date.new(1990, 1, 1)
  m.birth_time = Time.new(2000, 1, 1, 8, 30)
  m.birth_place = "Bangkok"
  m.phone_number = "0812345678"
  m.credits = 0
end
puts "  ✓ ผู้ใช้: #{member.name} (ID: #{member.id})"
puts "  ✓ เครดิตเริ่มต้น: #{member.credits}"

# 3. Create Transaction
puts "\n3️⃣ สร้างรายการชำระเงิน:"
package = packages.first
transaction = member.transactions.create!(
  amount: package.price,
  credits: package.credits,
  payment_method: "promptpay",
  status: "pending"
)
puts "  ✓ รายการ: #{transaction.reference_number}"
puts "  ✓ จำนวนเงิน: ฿#{transaction.amount}"
puts "  ✓ เครดิตที่จะได้: #{transaction.credits}"
puts "  ✓ สถานะ: #{transaction.status}"

# 4. Generate QR Code
puts "\n4️⃣ สร้าง QR Code:"
promptpay_id = ENV["PROMPTPAY_ID"] || "0812345678"
generator = PromptpayQrGenerator.new(promptpay_id, transaction.amount)
qr_data = generator.generate
transaction.update!(promptpay_qr_data: qr_data)
puts "  ✓ PromptPay ID: #{promptpay_id}"
puts "  ✓ QR Data (first 50 chars): #{qr_data[0..50]}..."
puts "  ✓ QR URL: #{generator.generate_qr_code_url}"

# 5. Test Payment Verification
puts "\n5️⃣ ทดสอบการตรวจสอบสถานะ:"
puts "  ⏳ กำลังรอ 3 วินาที..."
sleep 3

result = PaymentVerificationService.check_transaction(transaction.id)
puts "  ✓ ผลการตรวจสอบ: #{result[:message]}"
puts "  ✓ สถานะชำระเงิน: #{result[:paid] ? 'ชำระแล้ว' : 'รอชำระ'}"

# 6. Simulate Payment (Force mark as paid)
puts "\n6️⃣ จำลองการชำระเงินสำเร็จ:"
transaction.reload.mark_as_paid!
puts "  ✓ สถานะ: #{transaction.status}"
puts "  ✓ เวลาชำระ: #{transaction.paid_at.strftime('%d/%m/%Y %H:%M')}"

# 7. Check Credits
puts "\n7️⃣ ตรวจสอบเครดิต:"
member.reload
puts "  ✓ เครดิตก่อนหน้า: 0"
puts "  ✓ เครดิตปัจจุบัน: #{member.credits}"
puts "  ✓ เพิ่มขึ้น: +#{transaction.credits}"

# 8. Test Fortune Reading with Credits
puts "\n8️⃣ ทดสอบการดูดวง (หักเครดิต):"
initial_credits = member.credits
puts "  ✓ เครดิตก่อนดูดวง: #{initial_credits}"

begin
  member.deduct_credits!(1)
  puts "  ✓ หักเครดิตสำเร็จ: -1"
  puts "  ✓ เครดิตคงเหลือ: #{member.reload.credits}"
rescue => e
  puts "  ❌ ข้อผิดพลาด: #{e.message}"
end

# 9. Test Expiration
puts "\n9️⃣ ทดสอบระบบหมดอายุ:"
old_transaction = member.transactions.create!(
  amount: 100,
  credits: 10,
  expires_at: 10.minutes.ago
)
puts "  ✓ สร้างรายการเก่า (หมดอายุแล้ว)"
puts "  ✓ Expired?: #{old_transaction.expired? ? 'ใช่' : 'ไม่'}"
puts "  ✓ Time remaining: #{old_transaction.time_remaining} นาที"

# 10. Summary
puts "\n" + "=" * 50
puts "📊 สรุปผลการทดสอบ"
puts "=" * 50
puts "✅ แพ็คเกจทั้งหมด: #{Package.active.count}"
puts "✅ รายการทั้งหมด: #{Transaction.count}"
puts "✅ รายการที่จ่ายแล้ว: #{Transaction.paid.count}"
puts "✅ รายการรอชำระ: #{Transaction.pending.count}"
puts "✅ รายการหมดอายุ: #{Transaction.expired.count}"
puts "✅ เครดิตของ #{member.name}: #{member.credits}"
puts ""
puts "🌐 URL สำหรับทดสอบ:"
puts "  📦 เลือกแพ็คเกจ: http://localhost:3000/payments/new"
puts "  📜 ประวัติรายการ: http://localhost:3000/payments"
puts "  👤 โปรไฟล์: http://localhost:3000/profile"
puts ""
puts "🎉 ทดสอบเสร็จสมบูรณ์!"
