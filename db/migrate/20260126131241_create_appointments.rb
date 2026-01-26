class CreateAppointments < ActiveRecord::Migration[8.0]
  def change
    create_table :appointments do |t|
      t.references :patient, null: false, foreign_key: true
      t.references :treatment, null: false, foreign_key: true
      t.decimal :total_price, precision: 10, scale: 2, null: false

      t.timestamps
    end
  end
end
