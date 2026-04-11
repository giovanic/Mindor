class CreatePatients < ActiveRecord::Migration[8.0]
  def change
    create_table :patients do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.date :date_of_birth
      t.string :gender
      t.text :cpf_ciphertext
      t.string :phone
      t.string :email
      t.string :blood_type
      t.text :allergies
      t.text :medical_history_ciphertext
      t.datetime :lgpd_consent_at
      t.string :lgpd_consent_ip

      t.timestamps
    end

    add_index :patients, [ :user_id, :name ]
  end
end
