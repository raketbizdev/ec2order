# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# User.find_each do |u|
#   u.create_profile! unless u.profile
# end

# db/seeds.rb
%w[
  dashboard:view
  users:read users:create users:update users:delete
  menu:read menu:manage
  orders:read orders:update orders:refund
  reports:view
  billing:view billing:update
].each { |k| Permission.find_or_create_by!(key: k, label: k.titleize) }

# Create an initial Admin for platform bootstrapping
admin = User.find_or_create_by!(email: "admin@example.com") do |u|
  u.password = "Password123!"
end
admin.add_role(:admin)
puts "Seeded permissions and admin@example.com (admin)."

puts "Seeding IAM style permissions..."
Permission.seed_defaults!
puts "Done."