# The only place that talks to the LINE Messaging API (line-bot-api v2).
#
# Messages are plain hashes in LINE's own JSON format (camelCase keys); the SDK
# sends them unchanged. The SDK reports API errors through the status code
# instead of raising, so every call has to check it.
class LineMessaging
  class NotConfigured < StandardError; end
  class ApiError < StandardError; end

  HTTP_OPTIONS = { read_timeout: 10 }.freeze

  class << self
    # Tests replace these with clients that don't reach the network.
    attr_writer :api, :blob_api

    def channel_secret
      ENV["LINE_MESSAGING_CHANNEL_SECRET"].presence || Rails.application.credentials.dig(:line, :messaging_channel_secret)
    end

    def channel_token
      ENV["LINE_MESSAGING_CHANNEL_TOKEN"].presence || Rails.application.credentials.dig(:line, :messaging_channel_token)
    end

    # Raises Line::Bot::V2::WebhookParser::InvalidSignatureError unless LINE signed the body.
    def parse_events(body:, signature:)
      # An empty secret would accept signatures that anyone can compute.
      raise NotConfigured, "LINE_MESSAGING_CHANNEL_SECRET is not set" if channel_secret.blank?

      Line::Bot::V2::WebhookParser.new(channel_secret: channel_secret).parse(body: body, signature: signature.to_s)
    end

    # Both return whether LINE accepted the messages. Failures are logged, never raised:
    # a message that can't be sent must not break a payment or a webhook call.
    def reply(reply_token, messages)
      deliver("reply") do
        api.reply_message_with_http_info(reply_message_request: { replyToken: reply_token, messages: Array.wrap(messages) })
      end
    end

    def push(user_id, messages)
      deliver("push") do
        api.push_message_with_http_info(push_message_request: { to: user_id, messages: Array.wrap(messages) })
      end
    end

    def api
      @api ||= Line::Bot::V2::MessagingApi::ApiClient.new(channel_access_token: require_token, http_options: HTTP_OPTIONS)
    end

    def blob_api
      @blob_api ||= Line::Bot::V2::MessagingApi::ApiBlobClient.new(channel_access_token: require_token, http_options: HTTP_OPTIONS)
    end

    # Unwraps an SDK `*_with_http_info` response, raising ApiError on failure.
    def check!(response)
      body, status, _headers = response
      return body if status.between?(200, 299)

      raise ApiError, "LINE API returned #{status}: #{body.respond_to?(:message) ? body.message : body}"
    end

    private

    def deliver(kind)
      check!(yield)
      true
    rescue StandardError => e
      Rails.logger.error("LINE #{kind} failed: #{e.class}: #{e.message}")
      false
    end

    def require_token
      channel_token.presence || raise(NotConfigured, "LINE_MESSAGING_CHANNEL_TOKEN is not set")
    end
  end
end
