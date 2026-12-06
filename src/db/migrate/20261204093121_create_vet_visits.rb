class CreateVetVisits < ActiveRecord::Migration[8.1]
  def change
    create_table :vet_visits do |t|
      t.references :pet, null: false, foreign_key: true
      t.date :visit_date, null: false
      t.string :veterinarian
      t.string :clinic
      t.text :diagnosis
      t.text :treatment
      t.text :notes

      t.timestamps
    end
  end
end