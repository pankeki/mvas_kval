class AlignPetsColumnsWithPhysicalModel < ActiveRecord::Migration[8.1]
  def change
    change_column :pets, :name, :string, limit: 150
    change_column :pets, :gender, :string, limit: 15, null: true
    change_column :pets, :microchip_number, :string, limit: 15
    change_column :pets, :photo, :string, limit: 250
  end
end
