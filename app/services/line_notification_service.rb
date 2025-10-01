class LineNotificationService
  def initialize
    @client = Line::Bot::Client.new do |config|
      config.channel_secret = ENV['LINE_MESSAGING_CHANNEL_SECRET'] || Rails.application.credentials.dig(:line, :messaging_channel_secret)
      config.channel_token = ENV['LINE_MESSAGING_CHANNEL_TOKEN'] || Rails.application.credentials.dig(:line, :messaging_channel_token)
    end
  end

  def send_payment_success(member, transaction)
    return unless member.provider == 'line' && member.uid.present?
    
    message = payment_success_message(member, transaction)
    push_message(member.uid, message)
  end

  def send_payment_pending(member, transaction)
    return unless member.provider == 'line' && member.uid.present?
    
    message = payment_pending_message(member, transaction)
    push_message(member.uid, message)
  end

  def send_credit_low_warning(member)
    return unless member.provider == 'line' && member.uid.present?
    
    message = credit_low_message(member)
    push_message(member.uid, message)
  end

  private

  def push_message(user_id, message)
    @client.push_message(user_id, message)
  rescue => e
    Rails.logger.error("Failed to send LINE message: #{e.message}")
  end

  def payment_success_message(member, transaction)
    {
      type: 'flex',
      altText: 'ชำระเงินสำเร็จ',
      contents: {
        type: 'bubble',
        hero: {
          type: 'box',
          layout: 'vertical',
          contents: [
            {
              type: 'text',
              text: '✅ ชำระเงินสำเร็จ',
              weight: 'bold',
              size: 'xl',
              color: '#FFFFFF'
            },
            {
              type: 'text',
              text: 'Payment Successful',
              size: 'sm',
              color: '#FFFFFF',
              margin: 'md'
            }
          ],
          backgroundColor: '#32CD32',
          paddingAll: '20px'
        },
        body: {
          type: 'box',
          layout: 'vertical',
          contents: [
            {
              type: 'box',
              layout: 'horizontal',
              contents: [
                {
                  type: 'text',
                  text: 'จำนวนเงิน',
                  size: 'sm',
                  color: '#999999',
                  flex: 0
                },
                {
                  type: 'text',
                  text: transaction.formatted_amount,
                  size: 'sm',
                  color: '#111111',
                  align: 'end',
                  weight: 'bold'
                }
              ]
            },
            {
              type: 'box',
              layout: 'horizontal',
              contents: [
                {
                  type: 'text',
                  text: 'เครดิตที่ได้รับ',
                  size: 'sm',
                  color: '#999999',
                  flex: 0
                },
                {
                  type: 'text',
                  text: "#{transaction.credits} เครดิต",
                  size: 'sm',
                  color: '#32CD32',
                  align: 'end',
                  weight: 'bold'
                }
              ],
              margin: 'md'
            },
            {
              type: 'box',
              layout: 'horizontal',
              contents: [
                {
                  type: 'text',
                  text: 'เครดิตรวม',
                  size: 'sm',
                  color: '#999999',
                  flex: 0
                },
                {
                  type: 'text',
                  text: "#{member.credits} เครดิต",
                  size: 'sm',
                  color: '#111111',
                  align: 'end',
                  weight: 'bold'
                }
              ],
              margin: 'md'
            },
            {
              type: 'separator',
              margin: 'xl'
            },
            {
              type: 'box',
              layout: 'vertical',
              contents: [
                {
                  type: 'text',
                  text: '🎉 ขยันขอบคุณสำหรับการสนับสนุนครับ!',
                  size: 'sm',
                  color: '#666666',
                  wrap: true,
                  margin: 'md'
                },
                {
                  type: 'text',
                  text: 'พิมพ์ "ดูดวงวันนี้" เพื่อเริ่มใช้เครดิตเลย',
                  size: 'sm',
                  color: '#666666',
                  wrap: true,
                  margin: 'md'
                }
              ],
              margin: 'xl'
            }
          ]
        },
        footer: {
          type: 'box',
          layout: 'vertical',
          contents: [
            {
              type: 'button',
              action: {
                type: 'message',
                label: '🔮 ดูดวงวันนี้',
                text: 'ดูดวงวันนี้'
              },
              style: 'primary',
              color: '#7B68EE'
            }
          ]
        }
      }
    }
  end

  def payment_pending_message(member, transaction)
    {
      type: 'text',
      text: "💳 รอการชำระเงิน\n\nจำนวน: #{transaction.formatted_amount}\nเครดิตที่จะได้รับ: #{transaction.credits} เครดิต\nอ้างอิง: #{transaction.reference_number}\n\nกรุณาสแกน QR Code และโอนเงินภายใน 15 นาที\n\n✅ เมื่อโอนเงินเรียบร้อยแล้ว ระบบจะแจ้งให้ทราบอัตโนมัติ"
    }
  end

  def credit_low_message(member)
    {
      type: 'text',
      text: "⚠️ เครดิตใกล้หมดแล้วครับ!\n\nเครดิตปัจจุบัน: #{member.credits} เครดิต\n\nเติมเครดิตเพื่อดูดวงต่อได้ที่เว็บไซต์:\n#{ENV['APP_URL'] || 'http://localhost:3000'}/payments"
    }
  end
end