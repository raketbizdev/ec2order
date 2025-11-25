class CreateLocationMenus < ActiveRecord::Migration[7.2]
  def change
    create_table :location_menus do |t|
      t.references :location, null: false, foreign_key: true
      t.references :menu,     null: false, foreign_key: true

      t.timestamps
    end

    add_index :location_menus, [ :location_id, :menu_id ], unique: true
  end
end
