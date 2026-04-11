class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body
      t.string :notification_type
      t.datetime :read_at
      t.string :url

      t.timestamps
    end

    add_index :notifications, [ :user_id, :read_at ]
  end
end
