class FixVaccinationsVetVisitForeignKey < ActiveRecord::Migration[8.1]
  def change
    remove_foreign_key :vaccinations, :vet_visits

    add_foreign_key :vaccinations, :vet_visits, on_delete: :cascade
  end
end