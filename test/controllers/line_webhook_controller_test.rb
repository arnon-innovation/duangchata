require "test_helper"

class LineWebhookControllerTest < ActionDispatch::IntegrationTest
  SECRET = "test-channel-secret"

  test "rejects a missing or wrong signature" do
    deliver message_event("เมนู"), signature: nil
    assert_response :bad_request

    deliver message_event("เมนู"), signature: "wrong"
    assert_response :bad_request
    assert_empty @line.requests
  end

  test "refuses every request while no channel secret is configured" do
    # Signed with the empty key, which is what an unset secret would amount to.
    deliver message_event("เมนู"), secret: "", signature: sign({ events: [ message_event("เมนู") ] }.to_json, "")
    assert_response :service_unavailable
  end

  test "accepts the empty request that LINE's Verify button sends" do
    deliver
    assert_response :ok
  end

  test "ignores events it has no answer for" do
    sticker = message_event("x").merge(message: { type: "sticker", id: "1", quoteToken: "q", packageId: "1", stickerId: "1", stickerResourceType: "STATIC" })
    unfollow = event("unfollow").except(:replyToken)

    deliver sticker, unfollow, event("somethingNew")
    assert_response :ok
    assert_empty @line.requests
  end

  test "asks people who have not registered to log in" do
    deliver message_event("ดูดวงวันนี้", user: "U-stranger")
    assert_includes reply["text"], "ยังไม่ได้ลงทะเบียน"
  end

  test "asks for the rest of an incomplete profile without charging" do
    assert_no_difference -> { members(:incomplete).reload.credits } do
      deliver message_event("ดูดวงวันนี้", user: "U-incomplete")
    end
    assert_includes reply["text"], "ยังไม่ครบถ้วน"
  end

  { "ดูดวงวันนี้" => [ "ผลการดูดวงรายวัน", 1 ],
    "ดูดวงสัปดาห์" => [ "ผลการดูดวงรายสัปดาห์", 2 ],
    "monthly" => [ "ผลการดูดวงรายเดือน", 3 ] }.each do |text, (title, cost)|
    test "#{text} replies with the reading and costs #{cost}" do
      assert_difference -> { members(:line).reload.credits }, -cost do
        deliver message_event(text)
      end
      assert_equal [ "flex", title ], reply.values_at("type", "altText")
      assert_empty blank_texts(reply), "LINE rejects messages with blank text"
    end
  end

  test "asking for the same reading again is free, even with no credits left" do
    deliver message_event("ดูดวงเดือน")
    members(:line).update!(credits: 0)
    deliver message_event("ดูดวงเดือน")

    assert_equal [ "ผลการดูดวงรายเดือน" ] * 2, @line.messages.map { |message| message["altText"] }
    assert_equal 0, members(:line).reload.credits
  end

  test "does not give a reading without enough credits" do
    members(:line).update!(credits: 2)

    assert_no_difference -> { FortuneReading.count } do
      deliver message_event("ดูดวงเดือน")
    end
    assert_includes reply["text"], "เครดิตไม่เพียงพอ"
    assert_equal 2, members(:line).reload.credits
  end

  { "ประวัติ" => "ยังไม่มีประวัติ", "โปรไฟล์" => "มะลิ", "เครดิต" => "10 เครดิต", "เติมเครดิต" => "แพ็กเกจยอดนิยม" }.each do |text, expected|
    test "#{text} replies with text" do
      deliver message_event(text)
      assert_includes reply["text"], expected
    end
  end

  test "anything else gets the help message with quick replies" do
    deliver message_event("สวัสดี")
    assert_includes reply["text"], "คำสั่งที่ใช้ได้"
    assert_equal 5, reply.dig("quickReply", "items").size
  end

  test "greets new and returning followers" do
    deliver event("follow", user: "U-stranger").merge(follow: { isUnblocked: false })
    assert_includes @line.messages.last["text"], "ยินดีต้อนรับสู่ระบบ"

    deliver event("follow").merge(follow: { isUnblocked: true })
    assert_includes @line.messages.last["text"], "คุณมะลิ"
  end

  test "still answers LINE when the reply cannot be sent" do
    @line.go_offline!
    deliver message_event("เมนู")
    assert_response :ok
  end

  private

  def event(type, user: "U-line-member")
    { type: type, mode: "active", timestamp: 1_700_000_000_000, webhookEventId: "01H", replyToken: "reply-token",
      deliveryContext: { isRedelivery: false }, source: { type: "user", userId: user } }
  end

  def message_event(text, user: "U-line-member")
    event("message", user: user).merge(message: { type: "text", id: "1", quoteToken: "q", text: text })
  end

  def deliver(*events, secret: SECRET, signature: :valid)
    body = { destination: "U-bot", events: events }.to_json
    signature = sign(body, SECRET) if signature == :valid
    headers = { "Content-Type" => "application/json", "User-Agent" => "LineBotWebhook/2.0", "X-Line-Signature" => signature }.compact

    with_env("LINE_MESSAGING_CHANNEL_SECRET" => secret) { post "/line/webhook", params: body, headers: headers }
  end

  def sign(body, secret)
    Base64.strict_encode64(OpenSSL::HMAC.digest("SHA256", secret, body))
  end

  def reply
    assert_response :ok
    assert_equal "reply-token", @line.requests.sole.body["replyToken"]
    @line.messages.sole
  end

  def blank_texts(node)
    case node
    when Hash
      own = node["type"] == "text" && node["text"].blank? ? [ node ] : []
      own + node.values.flat_map { |value| blank_texts(value) }
    when Array then node.flat_map { |value| blank_texts(value) }
    else []
    end
  end
end
