class RestaurantRolesController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!
  layout "dashboard"

  def index
    @roles = Role.where(resource: @current_restaurant).includes(:permissions).order(:name)
    @permissions = Permission.order(:key)
  end

  def create
    name = params.require(:role)[:name].to_s.parameterize.underscore
    role = Role.find_or_create_by!(name:, resource: @current_restaurant)
    attach_permissions(role, params[:permission_keys])
    redirect_to restaurant_roles_path(@current_restaurant), notice: "Role saved"
  end

  def update
    role = Role.where(resource: @current_restaurant).find(params[:id])
    role.update!(name: params.require(:role)[:name])
    attach_permissions(role, params[:permission_keys])
    redirect_to restaurant_roles_path(@current_restaurant), notice: "Role updated"
  end

  def destroy
    role = Role.where(resource: @current_restaurant).find(params[:id])
    role.destroy
    redirect_to restaurant_roles_path(@current_restaurant), notice: "Role removed"
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant || current_user.restaurants.friendly.find(params[:restaurant_id])
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to root_path, alert: "Not authorized"
    end
  end

  def attach_permissions(role, keys)
    keys = Array(keys).reject(&:blank?)
    role.permissions = Permission.where(key: keys)
    role.save!
  end
end