class StaffsController < ApplicationController
  before_action :set_restaurant
  before_action :require_owner!
  layout "dashboard"

  def index
    @staffs = @current_restaurant
                .users
                .includes(:profile)
                .where.not(id: current_user.id)
                .order(:email)
  end

  def new
    @staff = User.new
    @staff.build_profile
  end

  def create
    @staff = User.new(staff_params)
    @staff.password ||= SecureRandom.base58(12)

    @staff.created_by = current_user
    @staff.created_in_restaurant = @current_restaurant

    ActiveRecord::Base.transaction do
      @staff.save!

      Membership.find_or_create_by!(user: @staff, restaurant: @current_restaurant)

      assign_scoped_roles!(@staff, params[:role_names]) if params[:role_names].present?
    end

    redirect_to restaurant_staffs_path(@current_restaurant), notice: "Staff created"
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.record.errors.full_messages.to_sentence
    render :new, status: :unprocessable_entity
  end

  def edit
    @staff = @current_restaurant.users.find(params[:id])
    @staff.build_profile unless @staff.profile
  end

  def update
    @staff = @current_restaurant.users.find(params[:id])

    ActiveRecord::Base.transaction do
      @staff.update!(staff_params)
      assign_scoped_roles!(@staff, params[:role_names])
    end

    redirect_to restaurant_staffs_path(@current_restaurant), notice: "Staff updated"
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.record.errors.full_messages.to_sentence
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @staff = @current_restaurant.users.find(params[:id])
    @staff.roles.where(resource: @current_restaurant).destroy_all
    @staff.memberships.where(restaurant: @current_restaurant).destroy_all
    redirect_to restaurant_staffs_path(@current_restaurant), notice: "Staff removed"
  end

  private

  def set_restaurant
    @current_restaurant = current_restaurant ||
                          begin
                            restaurant_key = params[:restaurant_id].presence || session[:restaurant_id].presence
                            if restaurant_key
                              current_user.restaurants.friendly.find(restaurant_key)
                            else
                              nil
                            end
                          end

    unless @current_restaurant
      redirect_to restaurants_path, alert: "Select a restaurant first." and return
    end

    session[:restaurant_id] = @current_restaurant.id
  rescue ActiveRecord::RecordNotFound
    session.delete(:restaurant_id)
    redirect_to restaurants_path, alert: "Restaurant not found, please select one again." and return
  end

  def require_owner!
    unless current_user&.owner?(@current_restaurant) || current_user&.admin?
      redirect_to restaurants_path, alert: "Not authorized"
    end
  end

  def staff_params
    params.require(:user).permit(
      :email,
      :password,
      profile_attributes: %i[first_name last_name]
    )
  end

  def assign_scoped_roles!(user, role_names)
    names = Array(role_names).reject(&:blank?)
    # protect against privilege escalation from this UI
    raise CanCan::AccessDenied if names.any? { |r| %w[admin owner].include?(r.downcase) }

    user.roles.where(resource: @current_restaurant).destroy_all

    if names.any?
      names.each { |r| user.add_role(r.to_sym, @current_restaurant) }
    else
      user.add_role(:staff, @current_restaurant) unless user.has_role?(:staff, @current_restaurant)
    end
  end
end
