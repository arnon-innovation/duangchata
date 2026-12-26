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

  private

  def log_in_with
    post "/auth/line"
    assert_response :redirect
    sent = Rack::Utils.parse_query(URI(response.location).query)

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
    assert_match %r{/auth/failure}, response.location
    get profile_path
    assert_redirected_to new_session_path
  end
end
