class PromptpayQrGenerator
  # Development/test only. Production must set PROMPTPAY_ID, or customers would pay a stranger.
  PLACEHOLDER_ID = "0123456789123"

  # The account that receives the money: a mobile number (10 digits),
  # a national/tax ID (13 digits) or an e-wallet ID (15 digits).
  def self.promptpay_id
    ENV["PROMPTPAY_ID"].presence || (PLACEHOLDER_ID unless Rails.env.production?)
  end

  def self.configured?
    account_tag(promptpay_id).present?
  end

  # Sub-tag and value for the PromptPay merchant account field, or nil if the ID is unusable.
  def self.account_tag(id)
    digits = id.to_s.gsub(/\D/, "")

    case digits
    when /\A0\d{9}\z/ then [ "01", "0066#{digits[1..]}" ]
    when /\A\d{13}\z/ then [ "02", digits ]
    when /\A\d{15}\z/ then [ "03", digits ]
    end
  end

  def initialize(amount, reference_number)
    @amount = amount.to_f
    @reference_number = reference_number
  end

  def generate_qr_data
    payload = build_promptpay_payload
    qr_data = {
      payload: payload,
      amount: @amount,
      reference: @reference_number,
      promptpay_id: self.class.promptpay_id
    }

    qr_data
  end

  def generate_qr_code_base64
    require "rqrcode"

    payload = build_promptpay_payload
    qr_code = RQRCode::QRCode.new(payload, level: :m)

    # Generate PNG as base64
    png = qr_code.as_png(
      resize_gte_to: false,
      resize_exactly_to: false,
      fill: "white",
      color: "black",
      size: 300,
      border_modules: 4
    )

    Base64.strict_encode64(png.to_s)
  end

  private

  def build_promptpay_payload
    # EMV QR Code format for PromptPay
    payload = ""

    # Payload Format Indicator
    payload += format_tag("00", "01")

    # Point of Initiation Method (12 = one-time QR with a fixed amount)
    payload += format_tag("01", "12")

    # Merchant Account Information - PromptPay
    promptpay_data = ""
    promptpay_data += format_tag("00", "A000000677010111")  # PromptPay AID
    promptpay_data += format_tag(*account_tag)
    payload += format_tag("29", promptpay_data)

    # Merchant Category Code
    payload += format_tag("52", "0000")

    # Transaction Currency (THB = 764)
    payload += format_tag("53", "764")

    # Transaction Amount
    if @amount > 0
      payload += format_tag("54", sprintf("%.2f", @amount))
    end

    # Country Code
    payload += format_tag("58", "TH")

    # Merchant Name
    payload += format_tag("59", "Ounrak Fate")

    # Merchant City
    payload += format_tag("60", "Bangkok")

    # Additional Data Field
    additional_data = ""
    additional_data += format_tag("01", @reference_number)  # Bill Number
    payload += format_tag("62", additional_data)

    # The checksum covers its own tag and length ("6304"), which must stay in the payload.
    payload += "6304"
    payload + sprintf("%04X", calculate_crc16(payload))
  end

  def format_tag(tag, value)
    length = sprintf("%02d", value.length)
    "#{tag}#{length}#{value}"
  end

  def account_tag
    self.class.account_tag(self.class.promptpay_id) ||
      raise(ArgumentError, "PROMPTPAY_ID must be a 10-digit mobile number, a 13-digit tax ID or a 15-digit e-wallet ID")
  end

  def calculate_crc16(data)
    # CRC-16-CCITT calculation
    crc = 0xFFFF

    data.each_byte do |byte|
      crc ^= (byte << 8)
      8.times do
        if (crc & 0x8000) != 0
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF
        else
          crc = (crc << 1) & 0xFFFF
        end
      end
    end

    crc
  end
end
