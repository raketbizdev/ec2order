class Table < ApplicationRecord
  belongs_to :restaurant
  belongs_to :location

  validates :number, presence: true, uniqueness: { scope: :location_id }
  validates :seating_capacity, presence: true, numericality: { greater_than: 0 }

  before_validation :assign_incremental_number, on: :create
  before_validation :generate_qr_code_value, on: :create

  private

  def assign_incremental_number
    return if number.present? || location.blank?
    self.number = location.tables.maximum(:number).to_i + 1
  end

  def generate_qr_code_value
    return if qr_code.present?
    self.qr_code = "r=#{restaurant_id};loc=#{location_id};table=#{number};t=#{SecureRandom.hex(4)}"
  end
end
