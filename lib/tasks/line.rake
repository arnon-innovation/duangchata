namespace :line do
  desc "Setup LINE Rich Menu"
  task setup_rich_menu: :environment do
    require "line/bot"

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
      chatBarText: "เมนูดูดวง 🔮",
      areas: [
        # แถวบน
        {
          bounds: { x: 0, y: 0, width: 833, height: 843 },
          action: { type: "message", text: "ดูดวงวันนี้" }
        },
        {
          bounds: { x: 833, y: 0, width: 834, height: 843 },
          action: { type: "message", text: "ดูดวงสัปดาห์" }
        },
        {
          bounds: { x: 1667, y: 0, width: 833, height: 843 },
          action: { type: "message", text: "ดูดวงเดือน" }
        },
        # แถวล่าง
        {
          bounds: { x: 0, y: 843, width: 833, height: 843 },
          action: { type: "message", text: "ประวัติ" }
        },
        {
          bounds: { x: 833, y: 843, width: 834, height: 843 },
          action: { type: "message", text: "โปรไฟล์" }
        },
        {
          bounds: { x: 1667, y: 843, width: 833, height: 843 },
          action: { type: "uri", uri: ENV["APP_URL"] || "http://localhost:3000" }
        }
      ]
    }

    response = client.create_rich_menu(rich_menu)
    rich_menu_id = JSON.parse(response.body)["richMenuId"]

    puts "✅ Rich Menu created: #{rich_menu_id}"

    # อัปโหลดรูปภาพ (ถ้ามี)
    image_path = Rails.root.join("public", "line_richmenu.png")
    if File.exist?(image_path)
      File.open(image_path, "rb") do |file|
        client.create_rich_menu_image(rich_menu_id, file)
        puts "✅ Rich Menu image uploaded"
      end
    else
      puts "⚠️  Rich Menu image not found"
      puts "   Create a 2500x1686 image at: #{image_path}"
    end

    # ตั้งเป็น default
    client.set_default_rich_menu(rich_menu_id)
    puts "✅ Rich Menu set as default"
    puts "\n🎉 Setup completed! Rich Menu ID: #{rich_menu_id}"

  rescue => e
    puts "❌ Error: #{e.message}"
  end

  desc "List all LINE Rich Menus"
  task list_rich_menus: :environment do
    require "line/bot"

    client = Line::Bot::Client.new do |config|
      config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"]
      config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"]
    end

    response = client.get_rich_menu_list
    menus = JSON.parse(response.body)["richmenus"]

    if menus.empty?
      puts "ℹ️  No Rich Menus found"
    else
      puts "📋 Rich Menus (#{menus.size}):"
      menus.each do |menu|
        puts "\n  ID: #{menu['richMenuId']}"
        puts "  Name: #{menu['name']}"
        puts "  Chat Bar Text: #{menu['chatBarText']}"
        puts "  Selected: #{menu['selected']}"
      end
    end

    # ดู default rich menu
    default_response = client.get_default_rich_menu
    if default_response.status == 200
      default_id = JSON.parse(default_response.body)["richMenuId"]
      puts "\n✅ Default Rich Menu: #{default_id}"
    end

  rescue => e
    puts "❌ Error: #{e.message}"
  end

  desc "Delete LINE Rich Menu by ID"
  task :delete_rich_menu, [ :rich_menu_id ] => :environment do |t, args|
    require "line/bot"

    unless args[:rich_menu_id]
      puts "❌ Please provide Rich Menu ID"
      puts "Usage: rake line:delete_rich_menu[RICH_MENU_ID]"
      exit 1
    end

    client = Line::Bot::Client.new do |config|
      config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"]
      config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"]
    end

    client.delete_rich_menu(args[:rich_menu_id])
    puts "✅ Rich Menu deleted: #{args[:rich_menu_id]}"

  rescue => e
    puts "❌ Error: #{e.message}"
  end

  desc "Delete all LINE Rich Menus"
  task delete_all_rich_menus: :environment do
    require "line/bot"

    client = Line::Bot::Client.new do |config|
      config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"]
      config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"]
    end

    response = client.get_rich_menu_list
    menus = JSON.parse(response.body)["richmenus"]

    if menus.empty?
      puts "ℹ️  No Rich Menus to delete"
    else
      menus.each do |menu|
        client.delete_rich_menu(menu["richMenuId"])
        puts "✅ Deleted: #{menu['name']} (#{menu['richMenuId']})"
      end
      puts "\n🎉 All Rich Menus deleted!"
    end

  rescue => e
    puts "❌ Error: #{e.message}"
  end

  desc "Test LINE Bot connection"
  task test_connection: :environment do
    require "line/bot"

    puts "🔍 Testing LINE Bot connection..."
    puts "Channel Secret: #{ENV['LINE_MESSAGING_CHANNEL_SECRET']&.slice(0, 10)}..."
    puts "Channel Token: #{ENV['LINE_MESSAGING_CHANNEL_TOKEN']&.slice(0, 10)}..."

    client = Line::Bot::Client.new do |config|
      config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"]
      config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"]
    end

    # ทดสอบโดยดึง Rich Menu list
    response = client.get_rich_menu_list

    if response.status == 200
      puts "✅ Connection successful!"
      menus = JSON.parse(response.body)["richmenus"]
      puts "📊 Found #{menus.size} Rich Menu(s)"
    else
      puts "❌ Connection failed!"
      puts "Response: #{response.status} - #{response.body}"
    end

  rescue => e
    puts "❌ Error: #{e.message}"
  end
end
