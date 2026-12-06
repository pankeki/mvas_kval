class Medication < ApplicationRecord
  has_many :medication_courses, dependent: :restrict_with_error

  validates :name, presence: true
end