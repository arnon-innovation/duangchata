class LineWebhookController < ApplicationController
  protect_from_forgery except: [ :callback ]

  def callback
    body = request.body.read
    signature = request.env["HTTP_X_LINE_SIGNATURE"]

    unless client.validate_signature(body, signature)
      head :bad_request
      return
    end

    events = client.parse_events_from(body)

    events.each do |event|
      case event
      when Line::Bot::Event::Message
        case event.type
        when Line::Bot::Event::MessageType::Text
          handle_text_message(event)
        end
      when Line::Bot::Event::Follow
        handle_follow(event)
      when Line::Bot::Event::Unfollow
        handle_unfollow(event)
      end
    end

    head :ok
  end

  private

  def client
    @client ||= Line::Bot::Client.new do |config|
      config.channel_secret = ENV["LINE_MESSAGING_CHANNEL_SECRET"] || Rails.application.credentials.dig(:line, :messaging_channel_secret)
      config.channel_token = ENV["LINE_MESSAGING_CHANNEL_TOKEN"] || Rails.application.credentials.dig(:line, :messaging_channel_token)
    end
  end

  def handle_text_message(event)
    user_id = event["source"]["userId"]
    text = event.message["text"].strip

    # หา member จาก LINE UID
    member = Member.find_by(provider: "line", uid: user_id)

    if member.nil?
      # ยังไม่ได้ลงทะเบียน
      reply_message(event, register_message)
      return
    end

    # ตรวจสอบว่ากรอกข้อมูลครบหรือยัง
    unless member.completed_profile?
      reply_message(event, incomplete_profile_message)
      return
    end

    # ประมวลผลคำสั่ง
    case text.downcase
    when /ดูดวง.*วัน|fortune.*day|daily/i
      handle_daily_fortune(event, member)
    when /ดูดวง.*สัปดาห์|fortune.*week|weekly/i
      handle_weekly_fortune(event, member)
    when /ดูดวง.*เดือน|fortune.*month|monthly/i
      handle_monthly_fortune(event, member)
    when /ประวัติ|history/i
      handle_history(event, member)
    when /โปรไฟล์|profile/i
      handle_profile(event, member)
    when /เติมเครดิต|เติมเงิน|payment|topup/i
      handle_payment_info(event, member)
    when /เครดิต|credits/i
      handle_credit_balance(event, member)
    when /เมนู|menu|help/i
      reply_message_with_quick_reply(event, help_message, main_quick_replies)
    else
      reply_message_with_quick_reply(event, help_message, main_quick_replies)
    end
  end

  def handle_follow(event)
    user_id = event["source"]["userId"]

    # เช็คว่า member มีอยู่แล้วหรือยัง
    member = Member.find_by(provider: "line", uid: user_id)

    if member
      message = welcome_back_message(member)
    else
      message = welcome_new_user_message
    end

    reply_message_with_quick_reply(event, message, main_quick_replies)
  end

  def handle_unfollow(event)
    # อาจจะ log หรือทำอะไรเมื่อ user unfollow
    Rails.logger.info("User unfollowed: #{event['source']['userId']}")
  end

  def handle_daily_fortune(event, member)
    unless member.has_credits?(1)
      reply_message(event, insufficient_credits_message(1, member.credits))
      return
    end

    if member.deduct_credits!(1)
      calculator = FortuneCalculator.new(member)
      fortune = calculator.daily_fortune(Date.current)

      if fortune
        result = JSON.parse(fortune.result)
        message = daily_fortune_message(result, member)
        reply_message(event, message)
      else
        member.increment!(:credits, 1) # Refund credit
        reply_message(event, error_message)
      end
    else
      reply_message(event, insufficient_credits_message(1, member.credits))
    end
  end

  def handle_weekly_fortune(event, member)
    unless member.has_credits?(2)
      reply_message(event, insufficient_credits_message(2, member.credits))
      return
    end

    if member.deduct_credits!(2)
      calculator = FortuneCalculator.new(member)
      fortune = calculator.weekly_fortune(Date.current)

      if fortune
        result = JSON.parse(fortune.result)
        message = weekly_fortune_message(result, member)
        reply_message(event, message)
      else
        member.increment!(:credits, 2) # Refund credits
        reply_message(event, error_message)
      end
    else
      reply_message(event, insufficient_credits_message(2, member.credits))
    end
  end

  def handle_monthly_fortune(event, member)
    unless member.has_credits?(3)
      reply_message(event, insufficient_credits_message(3, member.credits))
      return
    end

    if member.deduct_credits!(3)
      calculator = FortuneCalculator.new(member)
      fortune = calculator.monthly_fortune(Date.current)

      if fortune
        result = JSON.parse(fortune.result)
        message = monthly_fortune_message(result, member)
        reply_message(event, message)
      else
        member.increment!(:credits, 3) # Refund credits
        reply_message(event, error_message)
      end
    else
      reply_message(event, insufficient_credits_message(3, member.credits))
    end
  end

  def handle_history(event, member)
    recent_readings = member.fortune_readings.recent.limit(5)
    message = history_message(recent_readings)
    reply_message(event, message)
  end

  def handle_profile(event, member)
    message = profile_message(member)
    reply_message(event, message)
  end

  def handle_payment_info(event, member)
    message = payment_info_message(member)
    reply_message(event, message)
  end

  def handle_credit_balance(event, member)
    message = credit_balance_message(member)
    reply_message(event, message)
  end

  def reply_message(event, messages)
    messages = [ messages ] unless messages.is_a?(Array)
    client.reply_message(event["replyToken"], messages)
  end

  def reply_message_with_quick_reply(event, message, quick_replies)
    message_with_quick_reply = message.merge(
      quickReply: {
        items: quick_replies
      }
    )
    client.reply_message(event["replyToken"], message_with_quick_reply)
  end

  # Quick Reply Templates

  def main_quick_replies
    [
      {
        type: "action",
        action: {
          type: "message",
          label: "🔮 ดูดวงวันนี้",
          text: "ดูดวงวันนี้"
        }
      },
      {
        type: "action",
        action: {
          type: "message",
          label: "📆 ดูดวงสัปดาห์",
          text: "ดูดวงสัปดาห์"
        }
      },
      {
        type: "action",
        action: {
          type: "message",
          label: "📋 ดูดวงเดือน",
          text: "ดูดวงเดือน"
        }
      },
      {
        type: "action",
        action: {
          type: "message",
          label: "📜 ประวัติ",
          text: "ประวัติ"
        }
      },
      {
        type: "action",
        action: {
          type: "message",
          label: "👤 โปรไฟล์",
          text: "โปรไฟล์"
        }
      }
    ]
  end

  # Message Templates

  def register_message
    {
      type: "text",
      text: "👋 สวัสดีค่ะ!\n\nคุณยังไม่ได้ลงทะเบียนในระบบ\nกรุณา Login ผ่านเว็บไซต์ก่อนนะคะ\n\n🔗 #{ENV['APP_URL'] || 'http://localhost:3000'}"
    }
  end

  def incomplete_profile_message
    {
      type: "text",
      text: "⚠️ ข้อมูลโปรไฟล์ยังไม่ครบถ้วน\n\nกรุณากรอกข้อมูล:\n• วันเกิด\n• เวลาเกิด\n• สถานที่เกิด\n• เบอร์โทร\n\nเพื่อดูดวงได้อย่างแม่นยำค่ะ\n\n🔗 แก้ไขโปรไฟล์: #{ENV['APP_URL'] || 'http://localhost:3000'}/profile/edit"
    }
  end

  def help_message
    {
      type: "text",
      text: "🔮 คำสั่งที่ใช้ได้:\n\n📅 ดูดวงวันนี้ - ดูดวงรายวัน\n📆 ดูดวงสัปดาห์ - ดูดวงรายสัปดาห์\n📋 ดูดวงเดือน - ดูดวงรายเดือน\n📜 ประวัติ - ดูประวัติการดูดวง\n👤 โปรไฟล์ - ดูข้อมูลของคุณ\n\nพิมพ์คำสั่งเพื่อเริ่มใช้งานค่ะ ✨"
    }
  end

  def welcome_new_user_message
    {
      type: "text",
      text: "🎉 ยินดีต้อนรับสู่ระบบดูดวง!\n\nกรุณา Login ผ่านเว็บไซต์และกรอกข้อมูลให้ครบก่อนนะคะ\n\n🔗 #{ENV['APP_URL'] || 'http://localhost:3000'}\n\nหลังจากนั้นคุณสามารถดูดวงผ่าน LINE ได้เลยค่ะ ✨"
    }
  end

  def welcome_back_message(member)
    {
      type: "text",
      text: "👋 ยินดีต้อนรับกลับมา คุณ#{member.name}!\n\nพร้อมดูดวงแล้วหรือยังคะ?\nพิมพ์ 'ดูดวงวันนี้' เพื่อเริ่มเลย ✨"
    }
  end

  def error_message
    {
      type: "text",
      text: "❌ เกิดข้อผิดพลาด\nกรุณาลองใหม่อีกครั้งค่ะ"
    }
  end

  def daily_fortune_message(result, member)
    {
      type: "flex",
      altText: "ผลการดูดวงรายวัน",
      contents: {
        type: "bubble",
        hero: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "text",
              text: "🔮 ดวงรายวัน",
              weight: "bold",
              size: "xl",
              color: "#FFFFFF"
            },
            {
              type: "text",
              text: result["date"],
              size: "sm",
              color: "#FFFFFF",
              margin: "md"
            }
          ],
          backgroundColor: "#7B68EE",
          paddingAll: "20px"
        },
        body: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "box",
              layout: "horizontal",
              contents: [
                {
                  type: "text",
                  text: "ดวงความโชคดี",
                  size: "sm",
                  color: "#999999",
                  flex: 0
                },
                {
                  type: "text",
                  text: "#{result['luck_score']}%",
                  size: "sm",
                  color: "#7B68EE",
                  align: "end",
                  weight: "bold"
                }
              ]
            },
            {
              type: "box",
              layout: "horizontal",
              contents: [
                {
                  type: "text",
                  text: "สีมงคล",
                  size: "sm",
                  color: "#999999",
                  flex: 0
                },
                {
                  type: "text",
                  text: result["lucky_color"],
                  size: "sm",
                  color: "#111111",
                  align: "end"
                }
              ],
              margin: "md"
            },
            {
              type: "box",
              layout: "horizontal",
              contents: [
                {
                  type: "text",
                  text: "ทิศมงคล",
                  size: "sm",
                  color: "#999999",
                  flex: 0
                },
                {
                  type: "text",
                  text: result["lucky_direction"],
                  size: "sm",
                  color: "#111111",
                  align: "end"
                }
              ],
              margin: "md"
            },
            {
              type: "separator",
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "📋 พยากรณ์",
                  weight: "bold",
                  size: "sm",
                  color: "#7B68EE"
                },
                {
                  type: "text",
                  text: result["prediction"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "💡 คำแนะนำ",
                  weight: "bold",
                  size: "sm",
                  color: "#FFA500"
                },
                {
                  type: "text",
                  text: result["advice"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            }
          ]
        },
        footer: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "text",
              text: "💰 เครดิตคงเหลือ: #{member.credits}",
              size: "xs",
              color: "#999999",
              align: "center"
            }
          ],
          paddingAll: "12px"
        }
      }
    }
  end

  def weekly_fortune_message(result, member)
    {
      type: "flex",
      altText: "ผลการดูดวงรายสัปดาห์",
      contents: {
        type: "bubble",
        hero: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "text",
              text: "📆 ดวงรายสัปดาห์",
              weight: "bold",
              size: "xl",
              color: "#FFFFFF"
            },
            {
              type: "text",
              text: "#{result['week_start']} - #{result['week_end']}",
              size: "sm",
              color: "#FFFFFF",
              margin: "md"
            }
          ],
          backgroundColor: "#4169E1",
          paddingAll: "20px"
        },
        body: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "🎯 ธีมประจำสัปดาห์",
                  weight: "bold",
                  size: "sm",
                  color: "#4169E1"
                },
                {
                  type: "text",
                  text: result["theme"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ]
            },
            {
              type: "separator",
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "✨ โอกาส",
                  weight: "bold",
                  size: "sm",
                  color: "#32CD32"
                },
                {
                  type: "text",
                  text: result["opportunities"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "⚠️ ความท้าทาย",
                  weight: "bold",
                  size: "sm",
                  color: "#FF6347"
                },
                {
                  type: "text",
                  text: result["challenges"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "💡 คำแนะนำ",
                  weight: "bold",
                  size: "sm",
                  color: "#FFA500"
                },
                {
                  type: "text",
                  text: result["advice"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            }
          ]
        }
      }
    }
  end

  def monthly_fortune_message(result, member)
    {
      type: "flex",
      altText: "ผลการดูดวงรายเดือน",
      contents: {
        type: "bubble",
        hero: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "text",
              text: "📋 ดวงรายเดือน",
              weight: "bold",
              size: "xl",
              color: "#FFFFFF"
            },
            {
              type: "text",
              text: result["month"],
              size: "sm",
              color: "#FFFFFF",
              margin: "md"
            }
          ],
          backgroundColor: "#9370DB",
          paddingAll: "20px"
        },
        body: {
          type: "box",
          layout: "vertical",
          contents: [
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "📊 ภาพรวม",
                  weight: "bold",
                  size: "sm",
                  color: "#9370DB"
                },
                {
                  type: "text",
                  text: result["overview"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ]
            },
            {
              type: "separator",
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "💼 การงาน",
                  weight: "bold",
                  size: "sm",
                  color: "#4169E1"
                },
                {
                  type: "text",
                  text: result["career"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "💕 ความรัก",
                  weight: "bold",
                  size: "sm",
                  color: "#FF69B4"
                },
                {
                  type: "text",
                  text: result["love"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "🏥 สุขภาพ",
                  weight: "bold",
                  size: "sm",
                  color: "#32CD32"
                },
                {
                  type: "text",
                  text: result["health"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            },
            {
              type: "box",
              layout: "vertical",
              contents: [
                {
                  type: "text",
                  text: "💰 การเงิน",
                  weight: "bold",
                  size: "sm",
                  color: "#FFD700"
                },
                {
                  type: "text",
                  text: result["finance"],
                  size: "sm",
                  color: "#666666",
                  wrap: true,
                  margin: "md"
                }
              ],
              margin: "xl"
            }
          ]
        }
      }
    }
  end

  def history_message(readings)
    if readings.empty?
      return {
        type: "text",
        text: "📜 ยังไม่มีประวัติการดูดวง\n\nพิมพ์ 'ดูดวงวันนี้' เพื่อเริ่มดูดวงค่ะ"
      }
    end

    text = "📜 ประวัติการดูดวง (5 ครั้งล่าสุด)\n\n"
    readings.each do |reading|
      type_name = FortuneReading.reading_type_name(reading.reading_type)
      text += "• #{type_name} - #{reading.reading_date.strftime('%d/%m/%Y')}\n"
    end
    text += "\n🔗 ดูเพิ่มเติม: #{ENV['APP_URL'] || 'http://localhost:3000'}/fortune_readings"

    {
      type: "text",
      text: text
    }
  end

  def profile_message(member)
    credit_status = member.credits > 0 ? "💰 เครดิต: #{member.credits}" : "⚠️ เครดิตหมด"
    
    {
      type: "text",
      text: "👤 โปรไฟล์ของคุณ\n\n📝 ชื่อ: #{member.name}\n🎂 วันเกิด: #{member.birth_date&.strftime('%d/%m/%Y') || 'ยังไม่ระบุ'}\n⏰ เวลาเกิด: #{member.birth_time&.strftime('%H:%M') || 'ยังไม่ระบุ'}\n📍 สถานที่เกิด: #{member.birth_place || 'ยังไม่ระบุ'}\n📞 เบอร์โทร: #{member.phone_number || 'ยังไม่ระบุ'}\n#{credit_status}\n\n🔗 แก้ไขโปรไฟล์: #{ENV['APP_URL'] || 'http://localhost:3000'}/profile/edit"
    }
  end

  def insufficient_credits_message(required, current)
    {
      type: "text",
      text: "💳 เครดิตไม่เพียงพอ\n\nต้องการ: #{required} เครดิต\nปัจจุบัน: #{current} เครดิต\n\n🛒 เติมเครดิตได้ที่:\n#{ENV['APP_URL'] || 'http://localhost:3000'}/payments\n\nหรือพิมพ์ 'เติมเครดิต' เพื่อดูข้อมูลเพิ่มเติม"
    }
  end

  def payment_info_message(member)
    packages = Package.active.by_position.limit(3)
    
    text = "💳 ข้อมูลการเติมเครดิต\n\n"
    text += "💰 เครดิตปัจจุบัน: #{member.credits}\n\n"
    text += "📦 แพ็กเกจแนะนำ:\n"
    
    packages.each do |package|
      bonus = package.bonus_percentage > 0 ? " (+#{package.bonus_percentage}%)" : ""
      text += "• #{package.name}: #{package.formatted_price} → #{package.credits} เครดิต#{bonus}\n"
    end
    
    text += "\n🔗 เติมเครดิต: #{ENV['APP_URL'] || 'http://localhost:3000'}/payments\n"
    text += "\n💡 ราคาต่อครั้ง:\n"
    text += "• ดูดวงรายวัน: 1 เครดิต\n"
    text += "• ดูดวงรายสัปดาห์: 2 เครดิต\n"
    text += "• ดูดวงรายเดือน: 3 เครดิต"

    {
      type: "text",
      text: text
    }
  end

  def credit_balance_message(member)
    if member.credits > 0
      usage_info = "\n\n💡 สามารถดูดวงได้:\n"
      usage_info += "• รายวัน: #{member.credits} ครั้ง\n"
      usage_info += "• รายสัปดาห์: #{member.credits / 2} ครั้ง\n"
      usage_info += "• รายเดือน: #{member.credits / 3} ครั้ง"
    else
      usage_info = "\n\n⚠️ กรุณาเติมเครดิตเพื่อใช้บริการ"
    end

    {
      type: "text",
      text: "💰 เครดิตของคุณ\n\nยอดคงเหลือ: #{member.credits} เครดิต#{usage_info}\n\n🛒 เติมเครดิต: #{ENV['APP_URL'] || 'http://localhost:3000'}/payments"
    }
  end
end
