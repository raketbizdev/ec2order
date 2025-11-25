# app/controllers/admin/users_controller.rb
class Admin::UsersController < ApplicationController
  before_action :require_admin!

  def create_admin
    u = User.new(user_params)
    if u.save
      u.add_role(:admin) # global
      redirect_to admin_users_path, notice: "Admin created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def create_owner
    u = User.new(user_params)
    if u.save
      u.add_role(:owner) # global
      # Optionally link owner to one or more restaurants via Membership
      redirect_to admin_users_path, notice: "Owner created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def require_admin!
    redirect_to root_path, alert: "Not authorized" unless current_user&.admin?
  end

  def user_params
    params.require(:user).permit(:email, :first_name, :last_name, :password)
  end
end
