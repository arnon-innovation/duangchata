class ReceiptGenerator
  def initialize(transaction)
    @transaction = transaction
    @member = transaction.member
  end

  # Not wired up yet: needs the prawn and prawn-table gems plus a Thai font.
  def generate
    require "prawn"
    require "prawn/table"

    Prawn::Document.new(page_size: "A4", margin: 50) do |pdf|
      # Header
      pdf.font("Helvetica", size: 24, style: :bold) do
        pdf.text "OUNRAK FATE", align: :center, color: "667EEA"
      end

      pdf.move_down 5
      pdf.font("Helvetica", size: 10) do
        pdf.text "ดูดวงออนไลน์ที่คุณไว้วางใจ", align: :center
      end

      pdf.move_down 20
      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Receipt Title
      pdf.font("Helvetica", size: 18, style: :bold) do
        pdf.text "ใบเสร็จรับเงิน / RECEIPT", align: :center
      end

      pdf.move_down 5
      pdf.font("Helvetica", size: 10) do
        pdf.text "เลขที่อ้างอิง: #{@transaction.reference_number}", align: :center
      end

      pdf.move_down 20

      # Customer Information
      customer_data = [
        [ "ชื่อ-นามสกุล", @member.name ],
        [ "อีเมล", @member.email || "-" ],
        [ "เบอร์โทรศัพท์", @member.phone_number || "-" ],
        [ "วันที่ทำรายการ", @transaction.created_at.strftime("%d/%m/%Y %H:%M:%S") ],
        [ "วันที่ชำระเงิน", @transaction.paid_at&.strftime("%d/%m/%Y %H:%M:%S") || "-" ]
      ]

      pdf.table(customer_data, width: pdf.bounds.width) do
        cells.border_width = 0.5
        cells.padding = 8
        column(0).font_style = :bold
        column(0).background_color = "F8F9FA"
        column(0).width = 150
      end

      pdf.move_down 20

      # Transaction Details
      pdf.font("Helvetica", size: 12, style: :bold) do
        pdf.text "รายละเอียดการทำรายการ"
      end

      pdf.move_down 10

      transaction_data = [
        [ "รายการ", "จำนวน", "ราคาต่อหน่วย", "รวม" ],
        [
          "แพ็คเกจเครดิต #{@transaction.credits} เครดิต",
          "1",
          "฿#{'%.2f' % @transaction.amount}",
          "฿#{'%.2f' % @transaction.amount}"
        ]
      ]

      pdf.table(transaction_data, width: pdf.bounds.width) do
        cells.border_width = 0.5
        cells.padding = 8
        row(0).font_style = :bold
        row(0).background_color = "667EEA"
        row(0).text_color = "FFFFFF"
        row(0).align = :center
        column(-1).align = :right
        column(-2).align = :right
        column(1).align = :center
      end

      pdf.move_down 20

      # Summary
      summary_data = [
        [ "ยอดรวม", "฿#{'%.2f' % @transaction.amount}" ],
        [ "ภาษีมูลค่าเพิ่ม 7%", "รวมอยู่แล้ว" ],
        [ "ยอดชำระทั้งหมด", "฿#{'%.2f' % @transaction.amount}" ]
      ]

      pdf.table(summary_data, position: :right, width: 300) do
        cells.border_width = 0.5
        cells.padding = 8
        column(0).font_style = :bold
        column(1).align = :right
        row(-1).font_style = :bold
        row(-1).background_color = "28A745"
        row(-1).text_color = "FFFFFF"
        row(-1).size = 14
      end

      pdf.move_down 30

      # Payment Method
      pdf.font("Helvetica", size: 10) do
        pdf.text "วิธีการชำระเงิน: PromptPay"
        pdf.text "สถานะ: #{payment_status_thai}"
      end

      pdf.move_down 20
      pdf.stroke_horizontal_rule
      pdf.move_down 10

      # Footer
      pdf.font("Helvetica", size: 8) do
        pdf.text "Ounrak Fate Co., Ltd.", align: :center
        pdf.text "123/45 ถนนพระราม 4 เขตปทุมวัน กรุงเทพฯ 10330", align: :center
        pdf.text "โทร: 02-xxx-xxxx | Email: support@ounrakfate.com", align: :center
        pdf.text "เลขประจำตัวผู้เสียภาษี: 0-1234-56789-01-2", align: :center
      end

      pdf.move_down 20

      # QR Code (optional)
      pdf.font("Helvetica", size: 8, style: :italic) do
        pdf.text "เอกสารนี้สร้างโดยระบบอัตโนมัติ", align: :center
        pdf.text "พิมพ์เมื่อ: #{Time.current.strftime('%d/%m/%Y %H:%M:%S')}", align: :center
      end

      # Page number
      pdf.number_pages "<page>/<total>", at: [ pdf.bounds.right - 50, 0 ], align: :right, size: 8
    end
  end

  private

  def payment_status_thai
    case @transaction.status
    when "confirmed"
      "ชำระเงินแล้ว"
    when "pending"
      "รอชำระเงิน"
    when "expired"
      "หมดอายุ"
    when "cancelled"
      "ยกเลิก"
    else
      @transaction.status
    end
  end
end
