# Rich Menu Setup for LINE Bot (same as: rails line:setup_rich_menu)
#
# วิธีใช้:
# 1. สร้างรูป Rich Menu ขนาด 2500x1686 pixels
# 2. เก็บไฟล์รูปใน public/line_richmenu.png
# 3. รันคำสั่ง: rails runner lib/tasks/setup_line_rich_menu.rb

id = LineRichMenu.setup
puts "🎉 Rich Menu created and set as default: #{id}"
puts "To delete it later, run: rails \"line:delete_rich_menu[#{id}]\""
