class PaymentsController < ApplicationController
  before_action :require_member_login
  before_action :set_transaction, only: [:show, :check_status, :cancel]

  def index
    @packages = Package.active.by_position
    @current_credits = current_member.credits
    @recent_transactions = current_member.transactions.recent.limit(5)
  end

  def new
    @package = Package.find(params[:package_id]) if params[:package_id]
    @packages = Package.active.by_position
    @current_credits = current_member.credits
  end

  def create
    @package = Package.find(params[:package_id]) if params[:package_id]
    
    if @package
      # Create transaction from package
      @transaction = current_member.transactions.build(
        amount: @package.price,
        credits: @package.credits,
        package: @package
      )
    else
      # Custom amount
      amount = params[:amount].to_f
      credits = calculate_credits_for_amount(amount)
      
      @transaction = current_member.transactions.build(
        amount: amount,
        credits: credits
      )
    end

    if @transaction.save
      # Generate PromptPay QR Code
      qr_generator = PromptpayQrGenerator.new(@transaction.amount, @transaction.reference_number)
      qr_data = qr_generator.generate_qr_data
      
      @transaction.update!(promptpay_qr_data: qr_data.to_json)
      
      # Send LINE notification if applicable
      if current_member.provider == 'line' && current_member.uid.present?
        LineNotificationService.new.send_payment_pending(current_member, @transaction)
      end
      
      redirect_to payment_path(@transaction), notice: 'กรุณาสแกน QR Code และโอนเงินภายใน 15 นาที'
    else
      @packages = Package.active.by_position
      @current_credits = current_member.credits
      render :new, status: :unprocessable_entity
    end
  end

  def show
    if @transaction.expired?
      redirect_to payments_path, alert: 'การทำรายการหมดอายุแล้ว กรุณาทำรายการใหม่'
      return
    end

    @qr_generator = PromptpayQrGenerator.new(@transaction.amount, @transaction.reference_number)
    @qr_code_base64 = @qr_generator.generate_qr_code_base64
    @time_remaining = @transaction.time_remaining
  end

  def check_status
    verification_service = PaymentVerificationService.new(@transaction)
    
    if verification_service.check_payment_status
      render json: { 
        status: 'confirmed', 
        message: 'ชำระเงินสำเร็จ!',
        redirect_url: root_path
      }
    elsif @transaction.expired?
      render json: { 
        status: 'expired', 
        message: 'การทำรายการหมดอายุแล้ว' 
      }
    else
      render json: { 
        status: 'pending', 
        time_remaining: @transaction.time_remaining
      }
    end
  end

  def cancel
    if @transaction.pending?
      @transaction.update!(status: 'cancelled')
      redirect_to payments_path, notice: 'ยกเลิกการทำรายการแล้ว'
    else
      redirect_to payment_path(@transaction), alert: 'ไม่สามารถยกเลิกได้'
    end
  end

  def history
    @transactions = current_member.transactions.recent.page(params[:page]).per(20)
  end

  private

  def require_member_login
    unless current_member
      redirect_to login_path, alert: 'กรุณา Login ก่อนใช้งาน'
    end
  end

  def set_transaction
    @transaction = current_member.transactions.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to payments_path, alert: 'ไม่พบรายการชำระเงิน'
  end

  def calculate_credits_for_amount(amount)
    # Base rate: 1 THB = 1 Credit
    # Add bonus for larger amounts
    if amount >= 1000
      (amount * 1.2).to_i  # 20% bonus
    elsif amount >= 500
      (amount * 1.1).to_i  # 10% bonus
    else
      amount.to_i
    end
  end
end
