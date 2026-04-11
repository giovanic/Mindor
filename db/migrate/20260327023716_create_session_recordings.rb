class CreateSessionRecordings < ActiveRecord::Migration[8.0]
  def change
    create_table :session_recordings do |t|
      t.references :consultation_record, null: false, foreign_key: true
      t.integer :processing_status, null: false, default: 0

      t.timestamps
    end
  end
end
