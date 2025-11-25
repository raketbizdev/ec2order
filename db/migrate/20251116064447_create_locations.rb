class CreateLocations < ActiveRecord::Migration[7.2]
  def change
    create_table :locations do |t|
      t.references :restaurant, null: false, foreign_key: true

      t.string :name, null: false
      t.string :code
      t.string :address
      t.string :city
      t.string :state
      t.string :postal_code
      t.string :country, default: "PH"
      t.string :status, default: "active"
      t.integer "available_tables", default: 0, null: false

      t.timestamps
    end
  end
end
