class MenuItem < ApplicationRecord
  belongs_to :restaurant
  belongs_to :menu
  belongs_to :location, optional: true

  has_one_attached  :primary_image
  has_many_attached :gallery_images

  validates :name,        presence: true
  validates :price_cents, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :available, -> { where(available: true) }

  def price
    price_cents.to_i / 100.0
  end

  def formatted_price
    # adjust currency format as you like
    "₱#{format('%.2f', price)}"
  end
end
