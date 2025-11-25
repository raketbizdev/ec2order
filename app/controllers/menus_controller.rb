class MenusController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!
  before_action :set_menu, only: %i[edit update destroy]
  before_action :set_form_collections, only: %i[new edit]

  layout "dashboard"

  def index
    @menus = @current_restaurant.menus.order(:name)
  end

  def new
    @menu = @current_restaurant.menus.build
  end

  def create
    @menu = @current_restaurant.menus.build(menu_params)

    if @menu.save
      redirect_to restaurant_menus_path(@current_restaurant),
                  notice: "Menu created."
    else
      set_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @menu.update(menu_params)
      redirect_to restaurant_menus_path(@current_restaurant),
                  notice: "Menu updated."
    else
      set_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @menu.destroy
    redirect_to restaurant_menus_path(@current_restaurant),
                notice: "Menu deleted."
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant
    redirect_to restaurants_path,
                alert: "Select a restaurant first." unless @current_restaurant
  end

  def set_menu
    @menu = @current_restaurant.menus.find(params[:id])
  end

  def set_form_collections
    @locations = @current_restaurant.locations.order(:name)
  end

  def menu_params
    params.require(:menu).permit(
      :name,
      :description,
      :active,
      location_ids: []
    )
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to restaurants_path, alert: "Not authorized"
    end
  end
end
