class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.references :member, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :status, default: "pending", null: false
      t.string :payment_method, default: "promptpay"
      t.text :promptpay_qr_data
      t.string :reference_number, null: false
      t.integer :credits, default: 0
      t.datetime :paid_at
      t.datetime :expires_at

      t.timestamps
    end

    add_index :transactions, :reference_number, unique: true
    add_index :transactions, :status
    add_index :transactions, [ :member_id, :status ]
  end
end
