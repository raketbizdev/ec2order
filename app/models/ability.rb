class Ability
  include CanCan::Ability

  # You pass current_restaurant from ApplicationController
  def initialize(user, current_restaurant:)
    user ||= User.new

    # Platform Admin: can do everything, including create Admins/Owners
    if user.admin?
      can :manage, :all
      return
    end

    # Owner: powerful within their restaurants; zero platform powers
    if user.owner?
      if current_restaurant && user.restaurants.exists?(id: current_restaurant.id)
        # CRUD staff accounts (non-admin/owner)
        can [ :read, :create, :update, :destroy ], User do |target|
          # target must be a member of this restaurant or being created for it
          next true if target.id.nil? # creating new staff
          target.restaurants.exists?(id: current_restaurant.id) && !target.admin? && !target.owner?
        end

        # Owner can manage restaurant-scoped roles & permissions for this restaurant
        can :manage, Role, resource: current_restaurant
        can :manage, Permission
        can :assign, Role, resource: current_restaurant
        can :assign, Permission
      end

      cannot :grant, :admin
      cannot :grant, :owner
      return
    end

    # Staff: permissions derive from restaurant-scoped roles
    if current_restaurant
      perms = user.roles.where(resource: current_restaurant)
                 .includes(:permissions).flat_map { |r| r.permissions.pluck(:key) }.uniq

      can :view, :dashboard if perms.include?("dashboard:view")

      if perms.include?("users:read");   can :read,   User; end
      if perms.include?("users:create"); can :create, User; end
      if perms.include?("users:update"); can :update, User; end
      if perms.include?("users:delete"); can :destroy, User; end

      if perms.include?("menu:manage")
        can :manage, Menu, restaurant_id: current_restaurant.id
      elsif perms.include?("menu:read")
        can :read,   Menu, restaurant_id: current_restaurant.id
      end

      can :read,   Order, restaurant_id: current_restaurant.id if perms.include?("orders:read")
      if perms.include?("orders:update")
        can [ :update, :refund ], Order, restaurant_id: current_restaurant.id
      end

      can :view,   :reports  if perms.include?("reports:view")
      can :view,   :billing  if perms.include?("billing:view")
      can :update, :billing  if perms.include?("billing:update")
    end
  end
end