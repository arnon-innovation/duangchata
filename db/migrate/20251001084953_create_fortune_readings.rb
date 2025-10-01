class CreateFortuneReadings < ActiveRecord::Migration[8.0]
  def change
    create_table :fortune_readings do |t|
      t.references :member, null: false, foreign_key: true
      t.date :reading_date, null: false
      t.string :reading_type, null: false
      t.text :result

      t.timestamps
    end

    add_index :fortune_readings, [ :member_id, :reading_date, :reading_type ],
              unique: true,
              name: 'index_fortune_readings_unique'
  end
end
