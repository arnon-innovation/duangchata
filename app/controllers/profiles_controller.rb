class ProfilesController < ApplicationController
  before_action :require_member_login

  def show
    @member = current_member
  end

  def edit
    @member = current_member
  end

  def update
    @member = current_member
    if @member.update(profile_params)
      redirect_to profile_path, notice: "Profile updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    params.require(:member).permit(:name, :birth_date, :birth_time, :birth_place, :phone_number, :latitude, :longitude)
  end
end
