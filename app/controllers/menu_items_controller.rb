class MenuItemsController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!
  before_action :set_menu_item, only: %i[edit update destroy]
  before_action :set_form_collections, only: %i[new edit]

  layout "dashboard"

  def index
  @menu_items = @current_restaurant.menu_items
                                   .includes(:menu, :location)
                                   .order("menus.name ASC, menu_items.name ASC")
  end

  def new
    @menu_item = @current_restaurant.menu_items.build
  end

  def create
    @menu_item = @current_restaurant.menu_items.build(menu_item_params)

    if @menu_item.save
      redirect_to restaurant_menu_items_path(@current_restaurant),
                  notice: "Menu item created."
    else
      set_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @menu_item.update(menu_item_params)
      redirect_to restaurant_menu_items_path(@current_restaurant),
                  notice: "Menu item updated."
    else
      set_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @menu_item.destroy
    redirect_to restaurant_menu_items_path(@current_restaurant),
                notice: "Menu item deleted."
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant
    unless @current_restaurant
      redirect_to restaurants_path, alert: "Select a restaurant first."
    end
  end

  def set_menu_item
    @menu_item = @current_restaurant.menu_items.find(params[:id])
  end

  def set_form_collections
    @menus     = @current_restaurant.menus.order(:name)
    @locations = @current_restaurant.locations.order(:name)
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to restaurants_path, alert: "Not authorized"
    end
  end

  def menu_item_params
    params.require(:menu_item).permit(
      :menu_id,        # chosen via dropdown
      :location_id,    # optional per location
      :name,
      :description,
      :price_cents,
      :photo_url,
      :available,
      :position,
      :primary_image,
      gallery_images: []
    ).merge(restaurant_id: @current_restaurant.id)
  end
end
