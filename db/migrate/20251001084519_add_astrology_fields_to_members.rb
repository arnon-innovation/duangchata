class AddAstrologyFieldsToMembers < ActiveRecord::Migration[8.0]
  def change
    add_column :members, :birth_date, :date
    add_column :members, :birth_time, :time
    add_column :members, :birth_place, :string
    add_column :members, :phone_number, :string
    add_column :members, :latitude, :decimal, precision: 10, scale: 8
    add_column :members, :longitude, :decimal, precision: 11, scale: 8
  end
end
