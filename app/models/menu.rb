class Menu < ApplicationRecord
  belongs_to :restaurant

  has_many :location_menus, dependent: :destroy
  has_many :locations, through: :location_menus
  has_many :menu_items, dependent: :destroy

  scope :active, -> { where(active: true) }

  validates :name, presence: true
end
