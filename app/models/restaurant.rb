class Restaurant < ApplicationRecord
  resourcify
  extend FriendlyId

  # Owner (creator)
  belongs_to :user

  # Memberships (IAM-style account membership)
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships

  # Locations (branches / physical sites)
  has_many :locations, dependent: :destroy
  has_many :tables, dependent: :destroy
  has_many :menus,      dependent: :destroy
  has_many :menu_items, dependent: :destroy

  has_one_attached :logo      # square-ish, we'll render as a circle
  has_one_attached :banner    # wide cover image

  friendly_id :name, use: :slugged

  def should_generate_new_friendly_id?
    slug.blank?
  end

  scope :active, -> { where(status: "active") }

  validates :name,
    presence: true,
    length: { minimum: 2 }

  validates :slug,
    presence: true,
    uniqueness: true

  validates :status,
    inclusion: { in: %w[active paused archived] }

  enum status: {
    active:   "active",
    paused:   "paused",
    archived: "archived"
  }

  STATUSES = {
    "active"   => "Active (taking orders)",
    "paused"   => "Paused (temporarily closed)",
    "archived" => "Archived (hidden)"
  }.freeze

  def self.status_options
    STATUSES.map { |value, label| [ label, value ] }
  end
end
