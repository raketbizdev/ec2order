class CreateMenuItems < ActiveRecord::Migration[7.2]
  def change
    create_table :menu_items do |t|
      t.references :menu, null: false, foreign_key: true
      t.references :restaurant, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true

      t.string  :name,        null: false
      t.text    :description
      t.integer :price_cents, null: false
      t.string  :photo_url
      t.boolean :available,   null: false, default: true

      t.integer :position

      t.timestamps
    end
  end
end
