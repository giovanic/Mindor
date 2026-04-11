class CreateAppointments < ActiveRecord::Migration[8.0]
  def change
    create_table :appointments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.datetime :scheduled_at, null: false
      t.integer :duration_minutes, null: false, default: 50
      t.integer :status, null: false, default: 0
      t.integer :consultation_type, null: false, default: 0
      t.text :notes_preview

      t.timestamps
    end

    add_index :appointments, [ :user_id, :scheduled_at ]
    add_index :appointments, [ :patient_id, :scheduled_at ]
    add_index :appointments, :status
  end
end
