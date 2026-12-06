class AddClinicToVaccinations < ActiveRecord::Migration[8.1]
  def change
    add_column :vaccinations, :clinic, :string
  end
end
