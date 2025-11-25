# app/models/permission.rb
class Permission < ApplicationRecord
  has_and_belongs_to_many :roles, join_table: :permissions_roles

  validates :key, presence: true, uniqueness: { case_sensitive: false }

  # Optional label used in UI. we will fill this from IamPermissions.
  # column :label already exists in your schema.

  scope :ordered, -> { order(:key) }

  # Seed or sync all IAM style permissions into the database.
  # Safe to run multiple times. it uses find_or_create_by!.
  def self.seed_defaults!
    IamPermissions::DEFINITIONS.each do |key, meta|
      find_or_create_by!(key: key) do |perm|
        perm.label = meta[:label]
      end
    end
  end
end
