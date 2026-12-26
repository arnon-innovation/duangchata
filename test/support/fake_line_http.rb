# Stands in for the network underneath the real LINE SDK clients. The SDK still builds
# every URL and JSON body itself, so an SDK upgrade that breaks our calls fails the tests.
class FakeLineHttp < Line::Bot::V2::HttpClient
  Request = Struct.new(:method, :path, :body, :content_type)
  Response = Struct.new(:code, :body) do
    def each_header = {}.each
  end

  attr_reader :requests

  def self.install
    new.tap do |fake|
      LineMessaging.api = Line::Bot::V2::MessagingApi::ApiClient.new(channel_access_token: "test")
      LineMessaging.blob_api = Line::Bot::V2::MessagingApi::ApiBlobClient.new(channel_access_token: "test")
      [ LineMessaging.api, LineMessaging.blob_api ].each { |api| api.instance_variable_set(:@http_client, fake) }
    end
  end

  def self.uninstall
    LineMessaging.api = LineMessaging.blob_api = nil
  end

  def initialize
    super(base_url: "https://line.test")
    @requests = []
    @responses = {}
  end

  # respond("GET /v2/bot/richmenu/list", 200, { richmenus: [] })
  def respond(endpoint, code, body = {})
    @responses[endpoint] = Response.new(code.to_s, body.to_json)
  end

  # Makes every call fail the way a network outage does.
  def go_offline!
    @offline = true
  end

  def messages
    requests.flat_map { |request| request.body.fetch("messages") }
  end

  private

  def perform_request(request:)
    raise SocketError, "network is down" if @offline

    json = request["Content-Type"] == "application/json"
    @requests << Request.new(request.method, request.uri.path, json ? JSON.parse(request.body) : request.body, request["Content-Type"])
    @responses.fetch("#{request.method} #{request.uri.path}") { Response.new("200", '{"sentMessages":[]}') }
  end
end
