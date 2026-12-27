require "test_helper"

class TestPromptPay < Minitest::Test
  def test_builds_a_payload_that_a_bank_app_can_parse
    fields = parse(payload(account: "081-234-5678"))

    assert_equal %w[00 01 29 52 53 54 58 59 60 62 63], fields.keys
    assert_equal %w[12 764 100.00 TH Shop Bangkok], fields.values_at("01", "53", "54", "58", "59", "60")
    assert_equal({ "00" => "A000000677010111", "01" => "0066812345678" }, parse(fields["29"]))
    assert_equal({ "01" => "PAY123" }, parse(fields["62"]))
  end

  def test_ends_with_the_checksum_of_everything_before_it
    # Published check value for CRC-16/CCITT-FALSE.
    assert_equal 0x29B1, Duangchata::PromptPay.crc16("123456789")

    assert_equal "6304", payload[-8, 4]
    assert_equal format("%04X", Duangchata::PromptPay.crc16(payload[0..-5])), payload[-4..]
  end

  def test_each_kind_of_account_has_its_own_sub_tag
    assert_equal [ "01", "0066812345678" ], Duangchata::PromptPay.account_tag("0812345678")
    assert_equal [ "02", "0105551234567" ], Duangchata::PromptPay.account_tag("0-1055-51234-56-7")
    assert_equal [ "03", "004999000288505" ], Duangchata::PromptPay.account_tag("004999000288505")
  end

  def test_rejects_unusable_accounts
    [ nil, "", "12345", "1812345678" ].each do |account|
      refute Duangchata::PromptPay.valid_account?(account)
      assert_raises(ArgumentError) { payload(account: account) }
    end
  end

  def test_rejects_amounts_a_customer_cannot_pay
    [ 0, -1, 0.001, Float::NAN, Float::INFINITY, 10_000_000_000 ].each do |amount|
      assert_raises(ArgumentError, "accepted #{amount}") { payload(amount: amount) }
    end
  end

  def test_rejects_text_that_would_corrupt_the_payload
    assert_raises(ArgumentError) { payload(merchant_name: "ร้านดูดวง") }
    assert_raises(ArgumentError) { payload(merchant_name: "x" * 26) }
    assert_raises(ArgumentError) { payload(merchant_city: "") }
    assert_raises(ArgumentError) { payload(reference: "PAY\n1") }
    assert_raises(ArgumentError) { payload(reference: nil) }
  end

  private

  def payload(**overrides)
    Duangchata::PromptPay.payload(account: "0812345678", amount: 100, reference: "PAY123", merchant_name: "Shop", **overrides)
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
