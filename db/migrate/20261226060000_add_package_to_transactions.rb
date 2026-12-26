class AddPackageToTransactions < ActiveRecord::Migration[8.1]
  def change
    # Nullable: custom-amount top-ups have no package.
    add_reference :transactions, :package, null: true, foreign_key: true
  end
end
