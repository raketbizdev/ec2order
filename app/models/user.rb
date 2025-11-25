class User < ApplicationRecord
  rolify

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable

  # Owner relationship (creator/owner of restaurants)
  has_many :restaurants, dependent: :destroy

  # Tenant membership (user <-> restaurants via Membership)
  has_many :memberships, dependent: :destroy
  has_many :member_restaurants, through: :memberships, source: :restaurant

  has_one :profile, dependent: :destroy

  # Context passed in by controllers/services
  attr_accessor :created_by, :created_in_restaurant

  after_create :ensure_profile!
  after_create :assign_default_role!

  accepts_nested_attributes_for :profile, update_only: true

  def admin? = has_role?(:admin)

  # Helper to check owner role
  # user.owner?                -> has global :owner role
  # user.owner?(restaurant)    -> has :owner role for that restaurant
  def owner?(restaurant = nil)
    if restaurant
      has_role?(:owner, restaurant)
    else
      has_role?(:owner)
    end
  end

  private

  def ensure_profile!
    create_profile! unless profile
  end

  def assign_default_role!
    return unless roles.blank? # only if no roles yet

    if created_by&.has_role?(:owner, created_in_restaurant)
      # Owner of this restaurant created this user. default STAFF scoped to that restaurant
      add_role(:staff, created_in_restaurant)
    else
      # Self-signup or non owner creator. default global OWNER (platform-level)
      add_role(:owner)
    end
  end
end