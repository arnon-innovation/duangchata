# Rich Menu Setup for LINE Bot
#
# วิธีใช้:
# 1. สร้างรูป Rich Menu ขนาด 2500x1686 pixels (หรือ 2500x843 สำหรับ half height)
# 2. เก็บไฟล์รูปใน public/line_richmenu.png
# 3. รันคำสั่ง: rails runner lib/tasks/setup_line_rich_menu.rb

require "line/bot"

def setup_rich_menu
  client = Line::Bot::Client.new do |config|
    config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"]
    config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"]
  end

  # สร้าง Rich Menu
  rich_menu = {
    size: {
      width: 2500,
      height: 1686
    },
    selected: true,
    name: "Fortune Telling Menu",
    chatBarText: "เมนูดูดวง",
    areas: [
      {
        bounds: {
          x: 0,
          y: 0,
          width: 833,
          height: 843
        },
        action: {
          type: "message",
          text: "ดูดวงวันนี้"
        }
      },
      {
        bounds: {
          x: 833,
          y: 0,
          width: 834,
          height: 843
        },
        action: {
          type: "message",
          text: "ดูดวงสัปดาห์"
        }
      },
      {
        bounds: {
          x: 1667,
          y: 0,
          width: 833,
          height: 843
        },
        action: {
          type: "message",
          text: "ดูดวงเดือน"
        }
      },
      {
        bounds: {
          x: 0,
          y: 843,
          width: 833,
          height: 843
        },
        action: {
          type: "message",
          text: "ประวัติ"
        }
      },
      {
        bounds: {
          x: 833,
          y: 843,
          width: 834,
          height: 843
        },
        action: {
          type: "message",
          text: "โปรไฟล์"
        }
      },
      {
        bounds: {
          x: 1667,
          y: 843,
          width: 833,
          height: 843
        },
        action: {
          type: "uri",
          uri: ENV["APP_URL"] || "https://liff.line.me"
        }
      }
    ]
  }

  # สร้าง Rich Menu
  response = client.create_rich_menu(rich_menu)
  rich_menu_id = JSON.parse(response.body)["richMenuId"]

  puts "✅ Rich Menu created: #{rich_menu_id}"

  # อัปโหลดรูปภาพ (ถ้ามี)
  image_path = Rails.root.join("public", "line_richmenu.png")
  if File.exist?(image_path)
    File.open(image_path) do |file|
      client.create_rich_menu_image(rich_menu_id, file)
      puts "✅ Rich Menu image uploaded"
    end
  else
    puts "⚠️  Rich Menu image not found at #{image_path}"
    puts "   Please create a 2500x1686 image and save it as public/line_richmenu.png"
  end

  # ตั้งเป็น default Rich Menu
  response = client.set_default_rich_menu(rich_menu_id)
  puts "✅ Rich Menu set as default"

  puts "\n🎉 Rich Menu setup completed!"
  puts "Rich Menu ID: #{rich_menu_id}"
  puts "\nTo delete this Rich Menu later, run:"
  puts "rails runner \"client = Line::Bot::Client.new { |c| c.channel_secret = ENV['LINE_MESSAGING_CHANNEL_SECRET']; c.channel_token = ENV['LINE_MESSAGING_CHANNEL_TOKEN'] }; client.delete_rich_menu('#{rich_menu_id}')\""

rescue => e
  puts "❌ Error: #{e.message}"
  puts e.backtrace.first(5)
end

# รันฟังก์ชัน
setup_rich_menu if __FILE__ == $0
