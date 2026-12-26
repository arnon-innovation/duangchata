namespace :line do
  desc "Setup LINE Rich Menu"
  task setup_rich_menu: :environment do
    id = LineRichMenu.setup
    puts "🎉 Rich Menu created and set as default: #{id}"
  rescue => e
    abort "❌ Error: #{e.message}"
  end

  desc "List all LINE Rich Menus"
  task list_rich_menus: :environment do
    menus = LineRichMenu.list

    if menus.empty?
      puts "ℹ️  No Rich Menus found"
    else
      puts "📋 Rich Menus (#{menus.size}):"
      menus.each do |menu|
        puts "\n  ID: #{menu.rich_menu_id}"
        puts "  Name: #{menu.name}"
        puts "  Chat Bar Text: #{menu.chat_bar_text}"
        puts "  Selected: #{menu.selected}"
      end
    end

    default_id = LineRichMenu.default_id
    puts "\n✅ Default Rich Menu: #{default_id}" if default_id
  rescue => e
    abort "❌ Error: #{e.message}"
  end

  desc "Delete LINE Rich Menu by ID"
  task :delete_rich_menu, [ :rich_menu_id ] => :environment do |t, args|
    unless args[:rich_menu_id]
      abort "❌ Please provide Rich Menu ID\nUsage: rake line:delete_rich_menu[RICH_MENU_ID]"
    end

    LineRichMenu.delete(args[:rich_menu_id])
    puts "✅ Rich Menu deleted: #{args[:rich_menu_id]}"
  rescue => e
    abort "❌ Error: #{e.message}"
  end

  desc "Delete all LINE Rich Menus"
  task delete_all_rich_menus: :environment do
    menus = LineRichMenu.list

    if menus.empty?
      puts "ℹ️  No Rich Menus to delete"
    else
      menus.each do |menu|
        LineRichMenu.delete(menu.rich_menu_id)
        puts "✅ Deleted: #{menu.name} (#{menu.rich_menu_id})"
      end
      puts "\n🎉 All Rich Menus deleted!"
    end
  rescue => e
    abort "❌ Error: #{e.message}"
  end

  desc "Test LINE Bot connection"
  task test_connection: :environment do
    puts "🔍 Testing LINE Bot connection..."
    puts "Channel Secret: #{LineMessaging.channel_secret.present? ? 'set' : 'MISSING'}"
    puts "Channel Token: #{LineMessaging.channel_token.present? ? 'set' : 'MISSING'}"

    # ทดสอบโดยดึง Rich Menu list
    menus = LineRichMenu.list
    puts "✅ Connection successful!"
    puts "📊 Found #{menus.size} Rich Menu(s)"
  rescue => e
    abort "❌ Connection failed: #{e.message}"
  end
end
