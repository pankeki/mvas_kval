class AlignMedicationCoursesColumnsWithPhysicalModel < ActiveRecord::Migration[8.1]
  def change
    change_column_null :medication_courses, :frequency, true
    change_column_null :medication_courses, :start_date, true
    change_column :medication_courses, :notes, :text
  end
end