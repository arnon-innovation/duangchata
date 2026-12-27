class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  def current_member
    return @current_member if defined?(@current_member)

    @current_member = Member.find_by(id: session[:member_id]) if session[:member_id]
  end

  def require_member_login
    redirect_to new_session_path, alert: "You need to sign in first." unless current_member
  end
end
