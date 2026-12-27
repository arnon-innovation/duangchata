# Everything the LINE bot says, as message hashes in LINE's own JSON format.
module LineMessages
  extend self

  PURPLE = "#7B68EE"
  BLUE = "#4169E1"
  VIOLET = "#9370DB"
  GREEN = "#32CD32"
  ORANGE = "#FFA500"
  GREY = "#999999"
  DARK = "#111111"

  QUICK_REPLIES = {
    "🔮 ดูดวงวันนี้" => "ดูดวงวันนี้",
    "📆 ดูดวงสัปดาห์" => "ดูดวงสัปดาห์",
    "📋 ดูดวงเดือน" => "ดูดวงเดือน",
    "📜 ประวัติ" => "ประวัติ",
    "👤 โปรไฟล์" => "โปรไฟล์"
  }.freeze

  def site_url(path = "")
    "#{ENV['APP_URL'] || 'http://localhost:3000'}#{path}"
  end

  def with_quick_replies(message)
    items = QUICK_REPLIES.map { |label, text| { type: "action", action: { type: "message", label: label, text: text } } }
    message.merge(quickReply: { items: items })
  end

  def register
    text("👋 สวัสดีค่ะ!\n\nคุณยังไม่ได้ลงทะเบียนในระบบ\nกรุณา Login ผ่านเว็บไซต์ก่อนนะคะ\n\n🔗 #{site_url}")
  end

  def incomplete_profile
    text("⚠️ ข้อมูลโปรไฟล์ยังไม่ครบถ้วน\n\nกรุณากรอกข้อมูล:\n• วันเกิด\n• เวลาเกิด\n• สถานที่เกิด\n• เบอร์โทร\n\nเพื่อดูดวงได้อย่างแม่นยำค่ะ\n\n🔗 แก้ไขโปรไฟล์: #{site_url('/profile/edit')}")
  end

  def help
    text("🔮 คำสั่งที่ใช้ได้:\n\n📅 ดูดวงวันนี้ - ดูดวงรายวัน\n📆 ดูดวงสัปดาห์ - ดูดวงรายสัปดาห์\n📋 ดูดวงเดือน - ดูดวงรายเดือน\n📜 ประวัติ - ดูประวัติการดูดวง\n👤 โปรไฟล์ - ดูข้อมูลของคุณ\n\nพิมพ์คำสั่งเพื่อเริ่มใช้งานค่ะ ✨")
  end

  def welcome_new
    text("🎉 ยินดีต้อนรับสู่ระบบดูดวง!\n\nกรุณา Login ผ่านเว็บไซต์และกรอกข้อมูลให้ครบก่อนนะคะ\n\n🔗 #{site_url}\n\nหลังจากนั้นคุณสามารถดูดวงผ่าน LINE ได้เลยค่ะ ✨")
  end

  def welcome_back(member)
    text("👋 ยินดีต้อนรับกลับมา คุณ#{member.name}!\n\nพร้อมดูดวงแล้วหรือยังคะ?\nพิมพ์ 'ดูดวงวันนี้' เพื่อเริ่มเลย ✨")
  end

  def fortune(type, result, member)
    case type
    when "daily" then daily_fortune(result, member)
    when "weekly" then weekly_fortune(result)
    when "monthly" then monthly_fortune(result)
    end
  end

  def history(readings)
    return text("📜 ยังไม่มีประวัติการดูดวง\n\nพิมพ์ 'ดูดวงวันนี้' เพื่อเริ่มดูดวงค่ะ") if readings.empty?

    lines = readings.map { |reading| "• #{FortuneReading.reading_type_name(reading.reading_type)} - #{date(reading.reading_date)}" }
    text("📜 ประวัติการดูดวง (5 ครั้งล่าสุด)\n\n#{lines.join("\n")}\n\n🔗 ดูเพิ่มเติม: #{site_url('/fortune_readings')}")
  end

  def profile(member)
    unknown = "ยังไม่ระบุ"
    text(<<~TEXT.chomp)
      👤 โปรไฟล์ของคุณ

      📝 ชื่อ: #{member.name}
      🎂 วันเกิด: #{member.birth_date ? date(member.birth_date) : unknown}
      ⏰ เวลาเกิด: #{member.birth_time&.strftime('%H:%M') || unknown}
      📍 สถานที่เกิด: #{member.birth_place || unknown}
      📞 เบอร์โทร: #{member.phone_number || unknown}
      #{member.credits.positive? ? "💰 เครดิต: #{member.credits}" : '⚠️ เครดิตหมด'}

      🔗 แก้ไขโปรไฟล์: #{site_url('/profile/edit')}
    TEXT
  end

  def insufficient_credits(required, current)
    text("💳 เครดิตไม่เพียงพอ\n\nต้องการ: #{required} เครดิต\nปัจจุบัน: #{current} เครดิต\n\n🛒 เติมเครดิตได้ที่:\n#{site_url('/payments')}\n\nหรือพิมพ์ 'เติมเครดิต' เพื่อดูข้อมูลเพิ่มเติม")
  end

  def payment_info(member, packages)
    offers = packages.map do |package|
      bonus = " (+#{package.bonus_percentage}%)" if package.bonus_percentage.positive?
      "• #{package.name}: #{package.formatted_price} → #{package.credits} เครดิต#{bonus}\n"
    end
    prices = FortuneCalculator::COSTS.map { |type, cost| "• ดูดวง#{FortuneReading.reading_type_name(type)}: #{cost} เครดิต" }

    text("💳 ข้อมูลการเติมเครดิต\n\n💰 เครดิตปัจจุบัน: #{member.credits}\n\n📦 แพ็กเกจแนะนำ:\n#{offers.join}\n🔗 เติมเครดิต: #{site_url('/payments')}\n\n💡 ราคาต่อครั้ง:\n#{prices.join("\n")}")
  end

  def credit_balance(member)
    usage = if member.credits.positive?
      counts = FortuneCalculator::COSTS.map { |type, cost| "• #{FortuneReading.reading_type_name(type)}: #{member.credits / cost} ครั้ง" }
      "💡 สามารถดูดวงได้:\n#{counts.join("\n")}"
    else
      "⚠️ กรุณาเติมเครดิตเพื่อใช้บริการ"
    end

    text("💰 เครดิตของคุณ\n\nยอดคงเหลือ: #{member.credits} เครดิต\n\n#{usage}\n\n🛒 เติมเครดิต: #{site_url('/payments')}")
  end

  def payment_pending(transaction)
    text("💳 รอการชำระเงิน\n\nจำนวน: #{transaction.formatted_amount}\nเครดิตที่จะได้รับ: #{transaction.credits} เครดิต\nอ้างอิง: #{transaction.reference_number}\n\nกรุณาสแกน QR Code และโอนเงินภายใน 15 นาที\n\n✅ เมื่อโอนเงินเรียบร้อยแล้ว ระบบจะแจ้งให้ทราบอัตโนมัติ")
  end

  def payment_success(member, transaction)
    card(
      alt: "ชำระเงินสำเร็จ", title: "✅ ชำระเงินสำเร็จ", subtitle: "Payment Successful", color: GREEN,
      body: [
        row("จำนวนเงิน", transaction.formatted_amount, weight: "bold"),
        row("เครดิตที่ได้รับ", "#{transaction.credits} เครดิต", color: GREEN, weight: "bold").merge(margin: "md"),
        row("เครดิตรวม", "#{member.credits} เครดิต", weight: "bold").merge(margin: "md"),
        separator,
        box([ paragraph("🎉 ขยันขอบคุณสำหรับการสนับสนุนครับ!"), paragraph('พิมพ์ "ดูดวงวันนี้" เพื่อเริ่มใช้เครดิตเลย') ], margin: "xl")
      ],
      footer: box([ {
        type: "button", style: "primary", color: PURPLE,
        action: { type: "message", label: "🔮 ดูดวงวันนี้", text: "ดูดวงวันนี้" }
      } ])
    )
  end

  private

  def daily_fortune(result, member)
    card(
      alt: "ผลการดูดวงรายวัน", title: "🔮 ดวงรายวัน", subtitle: result["date"], color: PURPLE,
      body: [
        row("ดวงความโชคดี", "#{result['luck_score']}%", color: PURPLE, weight: "bold"),
        row("สีมงคล", result["lucky_color"]).merge(margin: "md"),
        row("ทิศมงคล", result["lucky_direction"]).merge(margin: "md"),
        separator,
        section("📋 พยากรณ์", result["prediction"], PURPLE).merge(margin: "xl"),
        section("💡 คำแนะนำ", result["advice"], ORANGE).merge(margin: "xl")
      ],
      footer: box([ text("💰 เครดิตคงเหลือ: #{member.credits}", size: "xs", color: GREY, align: "center") ], paddingAll: "12px")
    )
  end

  def weekly_fortune(result)
    card(
      alt: "ผลการดูดวงรายสัปดาห์", title: "📆 ดวงรายสัปดาห์", subtitle: "#{result['week_start']} - #{result['week_end']}", color: BLUE,
      body: [
        section("🎯 ธีมประจำสัปดาห์", result["theme"], BLUE),
        separator,
        section("✨ โอกาส", result["opportunities"], GREEN).merge(margin: "xl"),
        section("⚠️ ความท้าทาย", result["challenges"], "#FF6347").merge(margin: "xl"),
        section("💡 คำแนะนำ", result["advice"], ORANGE).merge(margin: "xl")
      ]
    )
  end

  def monthly_fortune(result)
    card(
      alt: "ผลการดูดวงรายเดือน", title: "📋 ดวงรายเดือน", subtitle: result["month"], color: VIOLET,
      body: [
        section("📊 ภาพรวม", result["overview"], VIOLET),
        separator,
        section("💼 การงาน", result["career"], BLUE).merge(margin: "xl"),
        section("💕 ความรัก", result["love"], "#FF69B4").merge(margin: "xl"),
        section("🏥 สุขภาพ", result["health"], GREEN).merge(margin: "xl"),
        section("💰 การเงิน", result["finance"], "#FFD700").merge(margin: "xl")
      ]
    )
  end

  # Building blocks of a Flex Message.

  def card(alt:, title:, subtitle:, color:, body:, footer: nil)
    hero = box([
      text(title, weight: "bold", size: "xl", color: "#FFFFFF"),
      text(subtitle, size: "sm", color: "#FFFFFF", margin: "md")
    ], backgroundColor: color, paddingAll: "20px")

    { type: "flex", altText: alt, contents: { type: "bubble", hero: hero, body: box(body), footer: footer }.compact }
  end

  def box(contents, layout: "vertical", **style) = { type: "box", layout: layout, contents: contents, **style }

  def text(content, **style) = { type: "text", text: content, **style }

  def separator = { type: "separator", margin: "xl" }

  # A label on the left and its value on the right.
  def row(label, value, color: DARK, **style)
    box([ text(label, size: "sm", color: GREY, flex: 0), text(value, size: "sm", color: color, align: "end", **style) ], layout: "horizontal")
  end

  def section(title, content, color)
    box([ text(title, weight: "bold", size: "sm", color: color), paragraph(content) ])
  end

  def paragraph(content) = text(content, size: "sm", color: "#666666", wrap: true, margin: "md")

  def date(value) = value.strftime("%d/%m/%Y")
end
