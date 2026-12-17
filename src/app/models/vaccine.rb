class Vaccine < ApplicationRecord
  before_validation :normalize_name

  validates :name,
            presence: true,
            length: { maximum: 150 },
            uniqueness: {
              case_sensitive: false,
              message: "ar šādu nosaukumu jau eksistē."
            }
  validates :description, length: { maximum: 1000 }, allow_blank: true

  has_many :vaccinations, dependent: :restrict_with_error

  private

  def normalize_name
    self.name = name.strip if name.present?
  end
end