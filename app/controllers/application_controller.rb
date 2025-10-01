class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
    helper_method :current_member, :member_signed_in?
  def index
    # Simple landing page
  end

    private

    def current_member
      return @current_member if defined?(@current_member)
      if session[:member_id]
        @current_member = Member.find_by(id: session[:member_id])
      else
        @current_member = nil
      end
    end

    def member_signed_in?
      current_member.present?
    end

    def require_member_login
      return if member_signed_in?
      redirect_to new_session_path, alert: "You need to sign in first."
    end
end
