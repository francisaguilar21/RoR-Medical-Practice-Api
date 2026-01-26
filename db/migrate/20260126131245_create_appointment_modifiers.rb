class CreateAppointmentModifiers < ActiveRecord::Migration[8.0]
  def change
    create_table :appointment_modifiers do |t|
      t.references :appointment, null: false, foreign_key: true
      t.references :modifier, null: false, foreign_key: true

      t.timestamps
    end

    add_index :appointment_modifiers, [ :appointment_id, :modifier_id ], unique: true
  end
end
