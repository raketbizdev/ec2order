class CreateRestaurants < ActiveRecord::Migration[7.2]
  def change
    create_table :restaurants do |t|
      t.string :name
      t.string :slug
      t.text :description
      t.string :phone
      t.string :status
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
