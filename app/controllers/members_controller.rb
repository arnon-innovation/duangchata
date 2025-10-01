class MembersController < ApplicationController
  before_action :require_member_login, only: [ :show ]

  def new
    @member = Member.new
  end

  def create
    @member = Member.new(member_params)
    if @member.save
      session[:member_id] = @member.id
      redirect_to root_path, notice: "Welcome! Your account has been created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @member = current_member
  end

  private

  def member_params
    params.require(:member).permit(:name, :email, :password, :password_confirmation)
  end
end
