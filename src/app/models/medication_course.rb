class MedicationCourse < ApplicationRecord
  belongs_to :pet
  belongs_to :medication
end