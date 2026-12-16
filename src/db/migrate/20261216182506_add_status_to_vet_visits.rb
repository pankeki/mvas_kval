class AddStatusToVetVisits < ActiveRecord::Migration[8.1]
  def up
    add_column :vet_visits, :status, :string, limit: 20

    change_column_default :vet_visits, :status, "Plānots"

    change_column_null :vet_visits, :status, false, "Plānots"
  end

  def down
    remove_column :vet_visits, :status
  end
end