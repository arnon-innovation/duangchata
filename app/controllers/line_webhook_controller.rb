class LineWebhookController < ApplicationController
  protect_from_forgery except: [ :callback ]

  def callback
    events = LineMessaging.parse_events(
      body: request.body.read,
      signature: request.headers["X-Line-Signature"]
    )

    events.each do |event|
      case event
      when Line::Bot::V2::Webhook::MessageEvent
        handle_text_message(event) if event.message.is_a?(Line::Bot::V2::Webhook::TextMessageContent)
      when Line::Bot::V2::Webhook::FollowEvent
        handle_follow(event)
      when Line::Bot::V2::Webhook::UnfollowEvent
        Rails.logger.info("User unfollowed: #{event.source&.user_id}")
      end
    end

    head :ok
  rescue Line::Bot::V2::WebhookParser::InvalidSignatureError
    head :bad_request
  rescue LineMessaging::NotConfigured => e
    Rails.logger.error("LINE webhook rejected: #{e.message}")
    head :service_unavailable
  end

  private

  def handle_text_message(event)
    member = member_for(event)
    message = if member.nil?
      LineMessages.register
    elsif !member.completed_profile?
      LineMessages.incomplete_profile
    else
      answer(event.message.text, member)
    end

    LineMessaging.reply(event.reply_token, message)
  end

  def handle_follow(event)
    member = member_for(event)
    message = member ? LineMessages.welcome_back(member) : LineMessages.welcome_new

    LineMessaging.reply(event.reply_token, LineMessages.with_quick_replies(message))
  end

  def answer(text, member)
    case text
    when /ดูดวง.*วัน|fortune.*day|daily/i then open_fortune(member, "daily")
    when /ดูดวง.*สัปดาห์|fortune.*week|weekly/i then open_fortune(member, "weekly")
    when /ดูดวง.*เดือน|fortune.*month|monthly/i then open_fortune(member, "monthly")
    when /ประวัติ|history/i then LineMessages.history(member.fortune_readings.recent.limit(5))
    when /โปรไฟล์|profile/i then LineMessages.profile(member)
    when /เติมเครดิต|เติมเงิน|payment|topup/i then LineMessages.payment_info(member, Package.active.by_position.limit(3))
    when /เครดิต|credits/i then LineMessages.credit_balance(member)
    else LineMessages.with_quick_replies(LineMessages.help)
    end
  end

  def open_fortune(member, type)
    reading, = FortuneCalculator.new(member).open(type)
    return LineMessages.insufficient_credits(FortuneCalculator::COSTS[type], member.credits) if reading.nil?

    LineMessages.fortune(type, JSON.parse(reading.result), member)
  end

  def member_for(event)
    Member.find_by(provider: "line", uid: event.source&.user_id)
  end
end
