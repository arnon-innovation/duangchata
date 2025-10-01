class PromptpayQrGenerator
  # PromptPay ID/Phone Number (13 digits for phone, or 15 digits for ID)
  PROMPTPAY_ID = ENV['PROMPTPAY_ID'] || '0123456789123'  # Replace with actual PromptPay ID
  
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
      promptpay_id: PROMPTPAY_ID
    }
    
    qr_data
  end

  def generate_qr_code_base64
    require 'rqrcode'
    
    payload = build_promptpay_payload
    qr_code = RQRCode::QRCode.new(payload, level: :m)
    
    # Generate PNG as base64
    png = qr_code.as_png(
      resize_gte_to: false,
      resize_exactly_to: false,
      fill: 'white',
      color: 'black',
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
    
    # Point of Initiation Method
    payload += format_tag("01", "11")
    
    # Merchant Account Information - PromptPay
    promptpay_data = ""
    promptpay_data += format_tag("00", "A000000677010111")  # PromptPay AID
    promptpay_data += format_tag("01", format_promptpay_id(PROMPTPAY_ID))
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
    
    # CRC16 (will be calculated and appended)
    payload += "6304"
    
    # Calculate CRC16
    crc = calculate_crc16(payload)
    payload = payload[0..-5] + sprintf("%04X", crc)
    
    payload
  end

  def format_tag(tag, value)
    length = sprintf("%02d", value.length)
    "#{tag}#{length}#{value}"
  end

  def format_promptpay_id(id)
    # Remove non-digits
    clean_id = id.gsub(/\D/, '')
    
    if clean_id.length == 10 && clean_id.start_with?('0')
      # Thai mobile number format: 0xxxxxxxxx -> 66xxxxxxxxx
      "0066" + clean_id[1..-1]
    elsif clean_id.length == 13
      # Thai ID number
      clean_id
    else
      # Default format
      clean_id
    end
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