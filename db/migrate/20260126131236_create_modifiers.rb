class CreateModifiers < ActiveRecord::Migration[8.0]
  def change
    create_table :modifiers do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.text :description
      t.decimal :price_adjustment, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :modifiers, :code, unique: true
  end
end
