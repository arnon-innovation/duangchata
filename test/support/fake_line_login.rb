# Stands in for LINE Login's token and profile endpoints. The gems still build the
# requests and check the ID token themselves.
module FakeLineLogin
  JSON_HEADERS = { "Content-Type" => "application/json" }.freeze

  class << self
    attr_accessor :id_token
  end

  # The gems keep the first HTTP configuration they are given, so this runs once.
  CONNECT = lambda do |faraday|
    faraday.adapter(:test) do |stub|
      stub.post("/oauth2/v2.1/token") do
        [ 200, JSON_HEADERS, { access_token: "test", token_type: "Bearer", expires_in: 3600, id_token: id_token }.to_json ]
      end
      stub.get("/oauth2/v2.1/userinfo") do
        [ 200, JSON_HEADERS, { sub: "U-new-member", name: "LINE Member" }.to_json ]
      end
    end
  end
  OpenIDConnect.http_config(&CONNECT)
end
