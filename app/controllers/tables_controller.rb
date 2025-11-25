class TablesController < ApplicationController
  before_action :set_restaurant
  before_action :set_table, only: %i[show edit update destroy]
  layout "dashboard"

  def index
    @tables = @restaurant.tables.includes(:location).order(:number)
  end

  def show
    @qr_link = restaurant_table_url(@restaurant, @table)
  end

  def new
    @table = @restaurant.tables.new
  end

  def create
    @table = @restaurant.tables.new(table_params)

    if @table.save
      redirect_to [ @restaurant, @table ], notice: "Table was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @table.update(table_params)
      redirect_to [ @restaurant, @table ], notice: "Table was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @table.destroy
    redirect_to restaurant_tables_path(@restaurant), notice: "Table was successfully deleted."
  end

  private

  def set_restaurant
    @restaurant = Restaurant.friendly.find(params[:restaurant_id])
    # if you are not using FriendlyId, use:
    # @restaurant = Restaurant.find_by!(slug: params[:restaurant_id])
  end

  def set_table
    @table = @restaurant.tables.find(params[:id])
  end

  def table_params
    params.require(:table).permit(:location_id, :number, :seating_capacity)
  end
end
