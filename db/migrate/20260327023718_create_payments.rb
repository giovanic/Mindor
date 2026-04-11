class CreatePayments < ActiveRecord::Migration[8.0]
  def change
    create_table :payments do |t|
      t.references :appointment, null: false, foreign_key: true
      t.decimal :amount, null: false, precision: 10, scale: 2
      t.string :currency, null: false, default: "BRL"
      t.integer :status, null: false, default: 0
      t.string :mercadopago_preference_id
      t.string :mercadopago_payment_id
      t.datetime :paid_at

      t.timestamps
    end

    add_index :payments, :mercadopago_payment_id
    add_index :payments, :status
  end
end
