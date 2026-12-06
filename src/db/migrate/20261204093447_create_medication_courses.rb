class CreateMedicationCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :medication_courses do |t|
      t.references :pet, null: false, foreign_key: true
      t.references :medication, null: false, foreign_key: true
      t.string :dose
      t.string :frequency
      t.date :start_date
      t.date :end_date
      t.text :notes

      t.timestamps
    end
  end
end
