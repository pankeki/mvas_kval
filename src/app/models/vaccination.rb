class Vaccination < ApplicationRecord
  belongs_to :pet
  belongs_to :vaccine
  belongs_to :vet_visit

  after_update_commit :remove_unread_reminders,
                      if: :saved_change_to_next_vaccination_date?
  before_destroy :remove_unread_reminders

  validates :vaccination_date, presence: true
  validates :clinic, length: { maximum: 150 }, allow_blank: true
  validates :notes, length: { maximum: 1000 }, allow_blank: true

  validate :next_vaccination_date_after_vaccination_date

  private

  def next_vaccination_date_after_vaccination_date
    return if vaccination_date.blank? || next_vaccination_date.blank?

    if next_vaccination_date <= vaccination_date
      errors.add(
        :base,
        "Nākamās vakcinācijas datumam jābūt vēlākam par vakcinācijas datumu"
      )
    end
  end

  def remove_unread_reminders
    Notification.where(
      vaccination_id: id,
      read: false
    ).destroy_all
  end
end