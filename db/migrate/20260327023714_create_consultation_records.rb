class CreateConsultationRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :consultation_records do |t|
      t.references :appointment, null: false, foreign_key: true
      t.text :notes
      t.text :resources
      t.text :summary
      t.text :transcript

      t.timestamps
    end
  end
end
