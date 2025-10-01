class AddLineFieldsToMembers < ActiveRecord::Migration[8.0]
  def change
    add_column :members, :provider, :string
    add_column :members, :uid, :string
    add_column :members, :line_profile, :text
    add_index :members, [ :provider, :uid ], unique: true
  end
end
