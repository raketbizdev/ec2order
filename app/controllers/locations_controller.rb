class LocationsController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!
  before_action :set_location, only: %i[show edit update destroy]
  before_action :set_form_collections, only: %i[new edit]

  layout "dashboard"

  def index
    @locations = @current_restaurant.locations
                                    .includes(:tables)
                                    .order(:name)
  end

  def show; end

  def new
    @location = @current_restaurant.locations.build
  end

  def create
    @location = @current_restaurant.locations.build(location_params)

    if @location.save
      redirect_to restaurant_locations_path(@current_restaurant), notice: "Location created."
    else
      set_form_collections
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @location.update(location_params)
      redirect_to restaurant_locations_path(@current_restaurant), notice: "Location updated."
    else
      set_form_collections
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @location.destroy
    redirect_to restaurant_locations_path(@current_restaurant), notice: "Location deleted."
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant
    redirect_to restaurants_path, alert: "Select a restaurant first." unless @current_restaurant
  end

  def set_location
    @location = @current_restaurant.locations.find(params[:id])
  end

  def set_form_collections
    # for the multi-select / checkboxes in the location form
    @menus = @current_restaurant.menus.order(:name)
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to restaurants_path, alert: "Not authorized"
    end
  end

  def location_params
    params.require(:location).permit(
      :name,
      :code,
      :address,
      :city,
      :state,
      :postal_code,
      :country,
      :status,
      :available_tables,
      menu_ids: []
    )
  end
end
