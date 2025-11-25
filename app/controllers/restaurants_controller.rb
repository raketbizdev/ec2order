class RestaurantsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_restaurant, only: [:show, :edit, :update, :destroy]
  layout "dashboard"

  # GET /restaurants
  def index
    @restaurants = current_user.restaurants.order(created_at: :desc)
  end

  # GET /restaurants/:id
  def show; end

  # GET /restaurants/new
  def new
    @restaurant = current_user.restaurants.build
  end

  # POST /restaurants
  def create
    @restaurant = current_user.restaurants.build(restaurant_params)

    ActiveRecord::Base.transaction do
      if @restaurant.save
        # make creator a member and owner of this restaurant
        Membership.find_or_create_by!(user: current_user, restaurant: @restaurant)
        current_user.add_role(:owner, @restaurant)

        # make this the active restaurant for the sidebar, session
        session[:restaurant_id] = @restaurant.id
        redirect_to @restaurant, notice: "Restaurant created."
      else
        render :new, status: :unprocessable_entity
      end
    end
  end

  # GET /restaurants/:id/edit
  def edit; end

  # PATCH/PUT /restaurants/:id
  def update
    if @restaurant.update(restaurant_params)
      redirect_to @restaurant, notice: "Restaurant updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /restaurants/:id
  def destroy
    @restaurant.destroy
    # clear selection if we deleted the active one
    session.delete(:restaurant_id) if session[:restaurant_id] == @restaurant.id
    redirect_to restaurants_path, notice: "Restaurant deleted."
  end

  private

  def set_restaurant
    # IMPORTANT, use :id here (friendly slug or id), scoped to current_user
    @restaurant = current_user.restaurants.friendly.find(params[:id])
    @current_restaurant = @restaurant
    session[:restaurant_id] = @restaurant.id
  end

  def restaurant_params
    params.require(:restaurant).permit(:name, :description, :phone, :status, :logo, :banner)
  end
end