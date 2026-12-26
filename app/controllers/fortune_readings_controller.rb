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
    open_reading("daily")
  end

  def weekly
    open_reading("weekly")
  end

  def monthly
    open_reading("monthly")
  end

  private

  def open_reading(type)
    @fortune_reading, charged = FortuneCalculator.new(current_member).open(type)

    if @fortune_reading.nil?
      return redirect_to payments_path, alert: "เครดิตไม่เพียงพอ กรุณาเติมเครดิตก่อนดูดวง (ต้องการ #{FortuneCalculator::COSTS[type]} เครดิต)"
    end

    @result = JSON.parse(@fortune_reading.result)
    flash.now[:notice] = if charged.zero?
      "ดวงนี้เปิดไว้แล้ว ไม่หักเครดิตเพิ่ม"
    else
      "ใช้ #{charged} เครดิต เหลือ #{current_member.credits} เครดิต"
    end
    render :show
  end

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
