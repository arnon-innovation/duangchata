require "test_helper"

class PromptpayQrGeneratorTest < ActiveSupport::TestCase
  test "pays the configured account the exact amount" do
    data = with_env("PROMPTPAY_ID" => "081-234-5678") { PromptpayQrGenerator.new(100, "PAY123").generate_qr_data }

    assert_equal Duangchata::PromptPay.payload(account: "0812345678", amount: 100, reference: "PAY123", merchant_name: "Ounrak Fate"), data[:payload]
    assert_equal [ 100.0, "PAY123", "081-234-5678" ], data.values_at(:amount, :reference, :promptpay_id)
  end

  test "production has no fallback account" do
    with_env("PROMPTPAY_ID" => nil) do
      assert PromptpayQrGenerator.configured?
      in_production do
        assert_not PromptpayQrGenerator.configured?
        assert_raises(ArgumentError) { PromptpayQrGenerator.new(100, "PAY123").generate_qr_data }
      end
    end
  end

  test "renders a PNG" do
    png = Base64.strict_decode64(PromptpayQrGenerator.new(100, "PAY123").generate_qr_code_base64)
    assert png.start_with?("\x89PNG".b)
  end
end
