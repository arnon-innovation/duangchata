module OunrakFate
  # Builds the text inside a PromptPay QR code (EMV merchant-presented format).
  # Drawing the QR image is left to the caller.
  module PromptPay
    APPLICATION_ID = "A000000677010111"
    MAX_AMOUNT = 9_999_999_999.99

    class << self
      # One-time QR for a fixed amount in baht.
      def payload(account:, amount:, reference:, merchant_name:, merchant_city: "Bangkok")
        merchant_account = account_tag(account) || raise(ArgumentError,
          "PromptPay account must be a 10-digit mobile number, a 13-digit tax ID or a 15-digit e-wallet ID")

        body = [
          field("00", "01"),                                              # Payload format
          field("01", "12"),                                              # One-time QR
          field("29", field("00", APPLICATION_ID) + field(*merchant_account)),
          field("52", "0000"),                                            # Merchant category
          field("53", "764"),                                             # Thai baht
          field("54", format_amount(amount)),
          field("58", "TH"),
          field("59", text(merchant_name, :merchant_name, 25)),
          field("60", text(merchant_city, :merchant_city, 15)),
          field("62", field("01", text(reference, :reference, 25))),      # Bill number
          "6304"                                                          # Checksum tag, itself part of the checksum
        ].join

        body + format("%04X", crc16(body))
      end

      def valid_account?(id)
        !account_tag(id).nil?
      end

      # Sub-tag and value for the merchant account field, or nil if the ID is unusable.
      def account_tag(id)
        digits = id.to_s.gsub(/\D/, "")

        case digits
        when /\A0\d{9}\z/ then [ "01", "0066#{digits[1..]}" ]
        when /\A\d{13}\z/ then [ "02", digits ]
        when /\A\d{15}\z/ then [ "03", digits ]
        end
      end

      # CRC-16/CCITT-FALSE
      def crc16(data)
        data.each_byte.reduce(0xFFFF) do |crc, byte|
          8.times.reduce(crc ^ (byte << 8)) do |value, _|
            shifted = value << 1
            shifted ^= 0x1021 if value.anybits?(0x8000)
            shifted & 0xFFFF
          end
        end
      end

      private

      def field(tag, value)
        "#{tag}#{format('%02d', value.length)}#{value}"
      end

      def format_amount(amount)
        formatted = format("%.2f", amount)
        return formatted if formatted.to_f.between?(0.01, MAX_AMOUNT)

        raise ArgumentError, "amount must be between 0.01 and #{format('%.2f', MAX_AMOUNT)} baht"
      end

      # Bank apps read lengths in bytes, so anything outside ASCII would corrupt the fields after it.
      def text(value, name, max_length)
        value = value.to_s
        return value if value.match?(/\A[\x20-\x7E]{1,#{max_length}}\z/)

        raise ArgumentError, "#{name} must be 1 to #{max_length} printable ASCII characters"
      end
    end
  end
end
