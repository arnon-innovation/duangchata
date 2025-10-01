# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create payment packages
puts "Creating payment packages..."

packages_data = [
  {
    name: "แพ็กเกจพื้นฐาน",
    credits: 100,
    price: 100.00,
    description: "เหมาะสำหรับผู้ใช้ทั่วไป ดูดวงได้ประมาณ 1-2 เดือน",
    position: 1
  },
  {
    name: "แพ็กเกจยอดนิยม", 
    credits: 600,
    price: 500.00,
    description: "คุ้มที่สุด! โบนัสพิเศษ 20% เหมาะสำหรับผู้ใช้งานประจำ",
    position: 2
  },
  {
    name: "แพ็กเกจพรีเมียม",
    credits: 1300,
    price: 1000.00,
    description: "สำหรับผู้ใช้หนัก โบนัสสูงสุด 30% ใช้ได้ยาวนาน",
    position: 3
  }
]

packages_data.each do |package_attrs|
  package = Package.find_or_initialize_by(name: package_attrs[:name])
  package.assign_attributes(package_attrs)
  package.save!
  puts "✅ Package created: #{package.name} (#{package.credits} credits for #{package.formatted_price})"
end

puts "\n🎉 Seed data created successfully!"
puts "\nPayment packages:"
Package.active.by_position.each do |package|
  bonus = package.bonus_percentage > 0 ? " (+#{package.bonus_percentage}% bonus)" : ""
  puts "  - #{package.name}: #{package.formatted_price} → #{package.credits} credits#{bonus}"
end
