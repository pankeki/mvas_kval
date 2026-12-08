class Vaccination < ApplicationRecord
  belongs_to :pet
  belongs_to :vaccine
  belongs_to :vet_visit

  validates :vaccination_date, presence: true

  validate :vaccination_date_not_is_blank
  validate :next_vaccination_date_after_vaccination_date

  private

  def vaccination_date_not_is_blank
    return if vaccination_date.blank?
  end

  def next_vaccination_date_after_vaccination_date
    return if vaccination_date.blank? || next_vaccination_date.blank?

    if next_vaccination_date <= vaccination_date
      errors.add(
        :base,
        "Nākamās vakcinācijas datumam jābūt vēlākam par vakcinācijas datumu"
      )
    end
  end
end