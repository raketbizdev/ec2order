class LocationMenu < ApplicationRecord
  belongs_to :location
  belongs_to :menu

  # Optional, but protects from cross restaurant linking
  validate :same_restaurant

  private

  def same_restaurant
    return if location.blank? || menu.blank?

    if location.restaurant_id != menu.restaurant_id
      errors.add(:base, "Menu and location must belong to the same restaurant")
    end
  end
end
