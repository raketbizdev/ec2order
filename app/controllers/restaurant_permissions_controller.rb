class RestaurantPermissionsController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!

  layout "dashboard"

  def index
    @permissions = Permission.order(:key)
  end

  def create
    p = Permission.new(permission_params)
    if p.save
      redirect_to restaurant_permissions_path(@current_restaurant), notice: "Permission added"
    else
      redirect_to restaurant_permissions_path(@current_restaurant), alert: p.errors.full_messages.to_sentence
    end
  end

  def destroy
    Permission.find(params[:id]).destroy
    redirect_to restaurant_permissions_path(@current_restaurant), notice: "Permission removed"
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant || current_user.restaurants.friendly.find(params[:restaurant_id])
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to restaurants_path, alert: "Not authorized"
    end
  end

  def permission_params
    params.require(:permission).permit(:key, :label)
  end
end
