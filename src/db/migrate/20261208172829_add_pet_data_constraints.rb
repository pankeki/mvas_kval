class AddPetDataConstraints < ActiveRecord::Migration[8.1]
  def change
    change_column :pets, :name, :string, limit: 100
    change_column_null :pets, :gender, false

    add_index :pets, :microchip_number,
              unique: true,
              where: "microchip_number IS NOT NULL AND microchip_number <> ''",
              name: "index_pets_on_unique_microchip_number"
  end
end