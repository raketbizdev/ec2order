class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_current_restaurant

  helper_method :current_restaurant

  rescue_from CanCan::AccessDenied do |_|
    redirect_to root_path, alert: "Not authorized"
  end

  # Pass the current_restaurant into CanCanCan
  def current_ability
    @current_ability ||= Ability.new(current_user, current_restaurant: current_restaurant)
  end

  protected

  # Devise strong params
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: [ profile_attributes: %i[first_name last_name phone bio avatar] ]
    )

    devise_parameter_sanitizer.permit(
      :account_update,
      keys: [ profile_attributes: %i[first_name last_name phone bio avatar] ]
    )
  end

  private

  # Resolve active restaurant (route param > session), scoped to current_user (as owner).
  def set_current_restaurant
    @current_restaurant = nil
    return unless current_user

    rid_or_slug =
      params[:restaurant_id].presence ||
      (controller_name == "restaurants" && params[:id].presence)

    if rid_or_slug
      begin
        @current_restaurant = current_user.restaurants.friendly.find(rid_or_slug)
        session[:restaurant_id] = @current_restaurant.id
        return
      rescue ActiveRecord::RecordNotFound
        # fall through to session lookup
      end
    end

    if session[:restaurant_id].present?
      @current_restaurant = current_user.restaurants.find_by(id: session[:restaurant_id])
      session.delete(:restaurant_id) if @current_restaurant.nil?
    end
  end

  def current_restaurant
    @current_restaurant
  end
end
