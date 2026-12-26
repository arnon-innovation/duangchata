line_client_id = ENV["LINE_CHANNEL_ID"] || Rails.application.credentials.dig(:line, :channel_id)
line_client_secret = ENV["LINE_CHANNEL_SECRET"] || Rails.application.credentials.dig(:line, :channel_secret)
line_redirect_uri = ENV["LINE_REDIRECT_URI"] || Rails.application.credentials.dig(:line, :redirect_uri) || "http://localhost:3000/auth/line/callback"

if line_client_id.blank? || line_client_secret.blank?
  Rails.logger.warn "[OmniAuth] LINE credentials missing. Set LINE_CHANNEL_ID and LINE_CHANNEL_SECRET or add to credentials: { line: { channel_id:, channel_secret:, redirect_uri: } }"
else
  Rails.application.config.middleware.use OmniAuth::Builder do
    provider :openid_connect,
      name: :line,
      scope: %w[openid profile email],
      response_type: :code,
      issuer: "https://access.line.me",
      discovery: false,
      # LINE signs web login ID tokens with the channel secret.
      client_signing_alg: "HS256",
      client_options: {
        identifier: line_client_id,
        secret: line_client_secret,
        redirect_uri: line_redirect_uri,
        authorization_endpoint: "https://access.line.me/oauth2/v2.1/authorize",
        token_endpoint: "https://api.line.me/oauth2/v2.1/token",
        userinfo_endpoint: "https://api.line.me/oauth2/v2.1/userinfo"
      }
  end
end

OmniAuth.config.allowed_request_methods = %i[post]
OmniAuth.config.silence_get_warning = true

require "omniauth/rails_csrf_protection"
