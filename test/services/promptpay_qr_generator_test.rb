require "test_helper"

class PromptpayQrGeneratorTest < ActiveSupport::TestCase
  test "builds a payload that a bank app can parse" do
    fields = with_env("PROMPTPAY_ID" => "081-234-5678") { parse(payload(100, "PAY123")) }

    assert_equal %w[00 01 29 52 53 54 58 59 60 62 63], fields.keys
    assert_equal "764", fields["53"]
    assert_equal "100.00", fields["54"]
    assert_equal "TH", fields["58"]
    assert_equal({ "00" => "A000000677010111", "01" => "0066812345678" }, parse(fields["29"]))
    assert_equal({ "01" => "PAY123" }, parse(fields["62"]))
  end

  test "ends with the checksum of everything before it" do
    # Published check value for CRC-16/CCITT-FALSE.
    assert_equal 0x29B1, crc("123456789")

    payload = payload(100, "PAY123")
    assert_equal "6304", payload[-8, 4]
    assert_equal format("%04X", crc(payload[0..-5])), payload[-4..]
  end

  test "tax IDs and e-wallet IDs use their own sub-tag" do
    assert_equal [ "02", "0105551234567" ], PromptpayQrGenerator.account_tag("0-1055-51234-56-7")
    assert_equal [ "03", "004999000288505" ], PromptpayQrGenerator.account_tag("004999000288505")
    assert_nil PromptpayQrGenerator.account_tag("12345")
  end

  test "production has no fallback account" do
    with_env("PROMPTPAY_ID" => nil) do
      assert PromptpayQrGenerator.configured?
      in_production do
        assert_not PromptpayQrGenerator.configured?
        assert_raises(ArgumentError) { payload(100, "PAY123") }
      end
    end
  end

  test "renders a PNG" do
    png = Base64.strict_decode64(PromptpayQrGenerator.new(100, "PAY123").generate_qr_code_base64)
    assert png.start_with?("\x89PNG".b)
  end

  private

  def payload(amount, reference)
    PromptpayQrGenerator.new(amount, reference).generate_qr_data[:payload]
  end

  def crc(data)
    PromptpayQrGenerator.new(0, "").send(:calculate_crc16, data)
  end

  # Splits an EMV string (2-digit tag, 2-digit length, value) into { tag => value }.
  def parse(data)
    fields = {}
    until data.empty?
      length = Integer(data[2, 2], 10)
      fields[data[0, 2]] = data[4, length]
      data = data[(4 + length)..]
    end
    fields
  end
end
