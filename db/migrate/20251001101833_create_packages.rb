class CreatePackages < ActiveRecord::Migration[8.0]
  def change
    create_table :packages do |t|
      t.string :name, null: false
      t.integer :credits, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.text :description
      t.boolean :active, default: true
      t.integer :position, default: 0

      t.timestamps
    end

    add_index :packages, :active
    add_index :packages, :position
  end
end
