class RemovePhotoFromPets < ActiveRecord::Migration[8.1]
  def change
    remove_column :pets, :photo, :string
  end
end
