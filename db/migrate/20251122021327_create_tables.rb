class CreateTables < ActiveRecord::Migration[7.2]
  def change
    create_table :tables do |t|
      t.references :location, null: false, foreign_key: true
      t.references :restaurant, null: false, foreign_key: true

      t.integer :number, null: false
      t.integer :seating_capacity, null: false, default: 2
      t.string  :qr_code

      t.timestamps
    end

    # unique table number inside each location
    add_index :tables, [ :location_id, :number ], unique: true
  end
end
