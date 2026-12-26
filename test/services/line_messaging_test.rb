require "test_helper"

class LineMessagingTest < ActiveSupport::TestCase
  test "sends messages to LINE exactly as written" do
    message = {
      type: "flex", altText: "ทดสอบ",
      contents: { type: "bubble", body: { type: "box", layout: "vertical", paddingAll: "20px",
                                          contents: [ { type: "text", text: "สวัสดี", wrap: true, flex: 0 } ] } }
    }

    assert LineMessaging.reply("token", message)
    assert_equal({ "replyToken" => "token", "messages" => [ message ] }.as_json, @line.requests.sole.body)
    assert_equal "/v2/bot/message/reply", @line.requests.sole.path
  end

  test "returns false when LINE refuses the message" do
    @line.respond("POST /v2/bot/message/push", 400, { message: "Invalid user" })
    assert_not LineMessaging.push("U1", { type: "text", text: "hi" })
  end

  test "returns false when LINE is unreachable or not configured" do
    @line.go_offline!
    assert_not LineMessaging.push("U1", { type: "text", text: "hi" })

    FakeLineHttp.uninstall
    with_env("LINE_MESSAGING_CHANNEL_TOKEN" => nil) do
      assert_not LineMessaging.push("U1", { type: "text", text: "hi" })
    end
  end
end
