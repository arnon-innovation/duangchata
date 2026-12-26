class PaymentsController < ApplicationController
  CUSTOM_AMOUNT_RANGE = (50..10_000)

  before_action :require_member_login
  before_action :require_promptpay, only: [ :create, :show ]
  before_action :set_transaction, only: [ :show, :check_status, :cancel ]

  def index
    @packages = Package.active.by_position
    @current_credits = current_member.credits
    @recent_transactions = current_member.transactions.recent.limit(5)
  end

  def new
    @packages = Package.active.by_position
    # Coming from a package card: show just that package.
    @packages = @packages.where(id: params[:package_id]) if params[:package_id].present?
    @current_credits = current_member.credits
  end

  def create
    if params[:package_id].present?
      package = Package.active.find_by(id: params[:package_id])
      return redirect_to(new_payment_path, alert: "ไม่พบแพ็กเกจที่เลือก") unless package

      attributes = { package: package, amount: package.price, credits: package.credits }
    else
      amount = params[:amount].to_i
      unless CUSTOM_AMOUNT_RANGE.cover?(amount)
        return redirect_to(payments_path, alert: "กรุณาระบุจำนวนเงิน 50 - 10,000 บาท")
      end

      attributes = { amount: amount, credits: calculate_credits_for_amount(amount) }
    end

    @transaction = current_member.transactions.create!(attributes)
    qr_generator = PromptpayQrGenerator.new(@transaction.amount, @transaction.reference_number)
    @transaction.update!(promptpay_qr_data: qr_generator.generate_qr_data.to_json)

    LineNotificationService.new.send_payment_pending(current_member, @transaction)

    redirect_to payment_path(@transaction), notice: "กรุณาสแกน QR Code และโอนเงินภายใน 15 นาที"
  end

  def show
    if @transaction.expired?
      redirect_to payments_path, alert: "การทำรายการหมดอายุแล้ว กรุณาทำรายการใหม่"
    elsif @transaction.confirmed?
      redirect_to payments_path, notice: "รายการนี้ชำระเงินเรียบร้อยแล้ว"
    elsif @transaction.cancelled?
      redirect_to payments_path, alert: "รายการนี้ถูกยกเลิกแล้ว"
    else
      @qr_generator = PromptpayQrGenerator.new(@transaction.amount, @transaction.reference_number)
      @qr_code_base64 = @qr_generator.generate_qr_code_base64
      @time_remaining = @transaction.time_remaining
    end
  end

  def check_status
    PaymentVerificationService.new(@transaction).check_payment_status

    # Read the status rather than the check's result: the payment may have been confirmed elsewhere.
    if @transaction.confirmed?
      render json: { status: "confirmed", message: "ชำระเงินสำเร็จ!", redirect_url: payments_path }
    elsif @transaction.expired?
      render json: { status: "expired", message: "การทำรายการหมดอายุแล้ว" }
    elsif @transaction.cancelled?
      render json: { status: "cancelled", message: "รายการนี้ถูกยกเลิกแล้ว" }
    else
      render json: { status: "pending", time_remaining: @transaction.time_remaining }
    end
  end

  def cancel
    if @transaction.cancel!
      redirect_to payments_path, notice: "ยกเลิกการทำรายการแล้ว", status: :see_other
    else
      redirect_to payments_path, alert: "ไม่สามารถยกเลิกได้", status: :see_other
    end
  end

  def history
    @transactions = current_member.transactions.recent.page(params[:page]).per(20)
  end

  private

  def require_member_login
    unless current_member
      redirect_to login_path, alert: "กรุณา Login ก่อนใช้งาน"
    end
  end

  def require_promptpay
    return if PromptpayQrGenerator.configured?

    Rails.logger.error("PROMPTPAY_ID is missing or invalid; payments are disabled")
    redirect_to payments_path, alert: "ขออภัย ระบบชำระเงินยังไม่พร้อมให้บริการ"
  end

  def set_transaction
    @transaction = current_member.transactions.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to payments_path, alert: "ไม่พบรายการชำระเงิน"
  end

  def calculate_credits_for_amount(amount)
    # Base rate: 1 THB = 1 Credit
    # Add bonus for larger amounts
    if amount >= 1000
      amount * 12 / 10  # 20% bonus
    elsif amount >= 500
      amount * 11 / 10  # 10% bonus
    else
      amount
    end
  end
end
