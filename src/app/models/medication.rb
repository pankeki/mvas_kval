class Medication < ApplicationRecord
  has_many :medication_courses, dependent: :restrict_with_error

  validates :name, presence: true,
            uniqueness: {
              case_sensitive: false,
              message: "ar šādu nosaukumu jau eksistē."
            }
end