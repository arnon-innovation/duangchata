class FortuneReadingsController < ApplicationController
  before_action :require_member_login
  before_action :check_profile_complete, except: [ :index ]

  def index
    @fortune_readings = current_member.fortune_readings.recent.limit(20)
  end

  def show
    @fortune_reading = current_member.fortune_readings.find(params[:id])
    @result = JSON.parse(@fortune_reading.result)
  end

  def daily
    calculator = FortuneCalculator.new(current_member)
    @fortune_reading = calculator.daily_fortune(Date.current)

    if @fortune_reading
      @result = JSON.parse(@fortune_reading.result)
      render :show
    else
      redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
    end
  end

  def weekly
    calculator = FortuneCalculator.new(current_member)
    @fortune_reading = calculator.weekly_fortune(Date.current)

    if @fortune_reading
      @result = JSON.parse(@fortune_reading.result)
      render :show
    else
      redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
    end
  end

  def monthly
    calculator = FortuneCalculator.new(current_member)
    @fortune_reading = calculator.monthly_fortune(Date.current)

    if @fortune_reading
      @result = JSON.parse(@fortune_reading.result)
      render :show
    else
      redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
    end
  end

  private

  def check_profile_complete
    unless current_member.completed_profile?
      redirect_to edit_profile_path, alert: "กรุณากรอกข้อมูลโปรไฟล์ให้ครบถ้วนก่อนดูดวง"
    end
  end
end
