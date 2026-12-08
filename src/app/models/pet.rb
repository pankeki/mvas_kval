class Pet < ApplicationRecord
  belongs_to :user

  has_one_attached :image

  validates :name, presence: true
  validates :species, presence: true

  has_many :vaccinations, dependent: :destroy
  has_many :vet_visits, dependent: :destroy
  has_many :medication_courses, dependent: :destroy

  validate :birth_date_not_in_future

  private

  def birth_date_not_in_future
    return if birth_date.blank?

    if birth_date > Date.current
      errors.add(
        :base,
        "Mājdzīvnieka dzimšanas datums nedrīkst būt nākotnē"
      )
    end
  end
end