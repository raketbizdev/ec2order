class Location < ApplicationRecord
  belongs_to :restaurant
  has_many :tables, dependent: :destroy

  has_many   :location_menus, dependent: :destroy
  has_many   :menus, through: :location_menus

  STATUSES = %w[active inactive].freeze

  validates :name, presence: true
  validates :status, inclusion: { in: STATUSES }



  # Derived counts

  def total_tables
    tables.count
  end

  def occupied_tables
    total_tables - available_tables.to_i
  end
end
