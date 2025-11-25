class CreateProfiles < ActiveRecord::Migration[7.2]
  def change
    create_table :profiles do |t|
      t.references :user, index: {:unique=>true}, null: false, foreign_key: true
      t.string :first_name
      t.string :last_name
      t.string :phone

      t.timestamps
    end
  end
end
