class PromptpayQrGenerator
  # Development/test only. Production must set PROMPTPAY_ID, or customers would pay a stranger.
  PLACEHOLDER_ID = "0123456789123"

  # The account that receives the money: a mobile number (10 digits),
  # a national/tax ID (13 digits) or an e-wallet ID (15 digits).
  def self.promptpay_id
    ENV["PROMPTPAY_ID"].presence || (PLACEHOLDER_ID unless Rails.env.production?)
  end

  def self.configured?
    Duangchata::PromptPay.valid_account?(promptpay_id)
  end

  def initialize(amount, reference_number)
    @amount = amount.to_f
    @reference_number = reference_number
  end

  def generate_qr_data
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

  def payload
    Duangchata::PromptPay.payload(
      account: self.class.promptpay_id,
      amount: @amount,
      reference: @reference_number,
      merchant_name: "Ounrak Fate"
    )
  end
end
