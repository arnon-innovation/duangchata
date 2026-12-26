class SessionsController < ApplicationController
  def new; end

  def create
    member = Member.find_by(email: params[:email])
    if member&.authenticate(params[:password])
      session[:member_id] = member.id
      redirect_to root_path, notice: "Signed in successfully."
    else
      flash.now[:alert] = "Invalid email or password"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Signed out."
  end

  def omniauth
    auth = request.env["omniauth.auth"]
    if auth.present?
      member = Member.from_omniauth(auth)
      session[:member_id] = member.id

      # Redirect to profile edit if profile is incomplete
      if member.completed_profile?
        redirect_to profile_path, notice: "เข้าสู่ระบบด้วย LINE สำเร็จ"
      else
        redirect_to edit_profile_path, notice: "เข้าสู่ระบบสำเร็จ กรุณากรอกข้อมูลให้ครบถ้วน"
      end
    else
      redirect_to login_path, alert: "LINE authentication failed"
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error("OmniAuth error: #{e.message}")
    redirect_to login_path, alert: "Could not sign in via LINE"
  end

  # OmniAuth sends members here when LINE sign-in fails or they cancel it.
  def omniauth_failure
    if params[:message].to_s.casecmp?("access_denied")
      redirect_to login_path, alert: "ยกเลิกการเข้าสู่ระบบด้วย LINE แล้ว"
    else
      redirect_to login_path, alert: "เข้าสู่ระบบด้วย LINE ไม่สำเร็จ กรุณาลองใหม่อีกครั้ง"
    end
  end

  # Fallback when middleware isn't mounted (usually due to missing credentials)
  def line_unavailable
    redirect_to login_path, alert: "LINE login is not available. Please check LINE_CHANNEL_ID/SECRET configuration."
  end
end
