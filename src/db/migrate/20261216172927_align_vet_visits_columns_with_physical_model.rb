class AlignVetVisitsColumnsWithPhysicalModel < ActiveRecord::Migration[8.1]
  def change
    change_column_null :vet_visits, :veterinarian, true
    change_column_null :vet_visits, :clinic, true
  end
end
