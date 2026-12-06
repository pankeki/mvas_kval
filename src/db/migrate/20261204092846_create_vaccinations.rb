class CreateVaccinations < ActiveRecord::Migration[8.1]
  def change
    create_table :vaccinations do |t|
      t.references :pet, null: false, foreign_key: true
      t.references :vaccine, null: false, foreign_key: true
      t.date :vaccination_date, null: false
      t.date :next_vaccination_date
      t.text :notes

      t.timestamps
    end
  end
end