class FortuneReadingsController < ApplicationController
  before_action :require_member_login
  before_action :check_profile_complete, except: [ :index ]
  before_action :check_credits, only: [ :daily, :weekly, :monthly ]

  def index
    @fortune_readings = current_member.fortune_readings.recent.limit(20)
    @current_credits = current_member.credits
  end

  def show
    @fortune_reading = current_member.fortune_readings.find(params[:id])
    @result = JSON.parse(@fortune_reading.result)
  end

  def daily
    if current_member.deduct_credits!(1)
      calculator = FortuneCalculator.new(current_member)
      @fortune_reading = calculator.daily_fortune(Date.current)

      if @fortune_reading
        @result = JSON.parse(@fortune_reading.result)
        flash.now[:notice] = "ใช้ 1 เครดิต เหลือ #{current_member.credits} เครดิต"
        render :show
      else
        current_member.increment!(:credits, 1) # Refund credit
        redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
      end
    else
      redirect_to payments_path, alert: "เครดิตไม่เพียงพอ กรุณาเติมเครดิตก่อนดูดวง"
    end
  end

  def weekly
    if current_member.deduct_credits!(2)
      calculator = FortuneCalculator.new(current_member)
      @fortune_reading = calculator.weekly_fortune(Date.current)

      if @fortune_reading
        @result = JSON.parse(@fortune_reading.result)
        flash.now[:notice] = "ใช้ 2 เครดิต เหลือ #{current_member.credits} เครดิต"
        render :show
      else
        current_member.increment!(:credits, 2) # Refund credits
        redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
      end
    else
      redirect_to payments_path, alert: "เครดิตไม่เพียงพอ กรุณาเติมเครดิตก่อนดูดวง (ต้องการ 2 เครดิต)"
    end
  end

  def monthly
    if current_member.deduct_credits!(3)
      calculator = FortuneCalculator.new(current_member)
      @fortune_reading = calculator.monthly_fortune(Date.current)

      if @fortune_reading
        @result = JSON.parse(@fortune_reading.result)
        flash.now[:notice] = "ใช้ 3 เครดิต เหลือ #{current_member.credits} เครดิต"
        render :show
      else
        current_member.increment!(:credits, 3) # Refund credits
        redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
      end
    else
      redirect_to payments_path, alert: "เครดิตไม่เพียงพอ กรุณาเติมเครดิตก่อนดูดวง (ต้องการ 3 เครดิต)"
    end
  end

  private

  def check_profile_complete
    unless current_member.completed_profile?
      redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
    end
  end

  def check_credits
    if current_member.credit_balance_low?
      flash.now[:warning] = "⚠️ เครดิตเหลือน้อย (#{current_member.credits}) กรุณาเติมเครดิตเพื่อใช้บริการต่อ"
    end
  end
end
