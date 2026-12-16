class Medication < ApplicationRecord
  has_many :medication_courses, dependent: :restrict_with_error

  validates :name,
            presence: true,
            length: { maximum: 150 },
            uniqueness: {
              case_sensitive: false,
              message: "ar šādu nosaukumu jau eksistē."
            }
end