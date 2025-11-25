class CreatePermissions < ActiveRecord::Migration[7.2]
  def change
    create_table :permissions do |t|
      t.string :key
      t.string :label

      t.timestamps
    end
    add_index :permissions, :key
  end
end
