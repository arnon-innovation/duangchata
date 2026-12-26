require "test_helper"
require_relative "../support/fake_line_login"

class LineLoginTest < ActionDispatch::IntegrationTest
  test "signs in with the HS256 token LINE sends for web login" do
    assert_difference -> { Member.where(provider: "line", uid: "U-new-member").count }, 1 do
      log_in_with { |claims| sign(claims) }
    end

    assert_redirected_to edit_profile_path
    get profile_path
    assert_response :success
    assert_select "body", /LINE Member/
  end

  test "rejects a token signed with another secret" do
    assert_rejected { |claims| sign(claims, secret: "x" * 32) }
  end

  test "rejects a token that is not signed" do
    assert_rejected { |claims| JSON::JWT.new(claims).to_s }
  end

  test "rejects a token signed with a key pair, which LINE does not use for web login" do
    assert_rejected { |claims| JSON::JWT.new(claims).sign(OpenSSL::PKey::RSA.new(2048), :RS256).to_s }
  end

  test "rejects a token made for another channel" do
    assert_rejected { |claims| sign(claims.merge(aud: "another-channel")) }
  end

  test "rejects a token from an earlier sign-in" do
    assert_rejected { |claims| sign(claims.merge(nonce: "earlier")) }
  end

  test "rejects an expired token" do
    assert_rejected { |claims| sign(claims.merge(exp: 1.minute.ago.to_i)) }
  end

  test "cancelling at LINE returns to the login page and says so" do
    sent = start_login
    get "/auth/line/callback", params: { error: "ACCESS_DENIED", error_description: "The resource owner denied the request.", state: sent.fetch("state") }

    follow_redirect!
    assert_redirected_to login_path
    follow_redirect!
    assert_response :success
    assert_select "body", /ยกเลิกการเข้าสู่ระบบด้วย LINE แล้ว/
  end

  test "the failure page does not repeat text from its address" do
    get "/auth/failure", params: { message: "call 0812345678", strategy: "line" }

    assert_redirected_to login_path
    assert_equal "เข้าสู่ระบบด้วย LINE ไม่สำเร็จ กรุณาลองใหม่อีกครั้ง", flash[:alert]
  end

  test "the failure page works without a reason" do
    get "/auth/failure"

    assert_redirected_to login_path
  end

  private

  def start_login
    post "/auth/line"
    assert_response :redirect
    Rack::Utils.parse_query(URI(response.location).query)
  end

  def log_in_with
    sent = start_login
    FakeLineLogin.id_token = yield(
      iss: "https://access.line.me", sub: "U-new-member", aud: ENV.fetch("LINE_CHANNEL_ID"),
      iat: Time.now.to_i, exp: 1.hour.from_now.to_i, nonce: sent.fetch("nonce")
    )
    get "/auth/line/callback", params: { code: "test", state: sent.fetch("state") }
  end

  def sign(claims, secret: ENV.fetch("LINE_CHANNEL_SECRET"))
    JSON::JWT.new(claims).sign(secret, :HS256).to_s
  end

  def assert_rejected(&token)
    assert_no_difference("Member.count") { log_in_with(&token) }
    follow_redirect!
    assert_redirected_to login_path
    assert_equal "เข้าสู่ระบบด้วย LINE ไม่สำเร็จ กรุณาลองใหม่อีกครั้ง", flash[:alert]
    get profile_path
    assert_redirected_to new_session_path
  end
end
