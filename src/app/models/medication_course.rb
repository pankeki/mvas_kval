class MedicationCourse < ApplicationRecord
  belongs_to :pet
  belongs_to :medication
  belongs_to :vet_visit, optional: true

  before_destroy :remove_unread_reminders

  validates :dose, presence: true, length: { maximum: 100 }
  validates :frequency, presence: true, length: { maximum: 150 }
  validates :start_date, presence: true
  validates :notes, length: { maximum: 1000 }, allow_blank: true

  validate :end_date_after_start_date

  after_update_commit :remove_unread_reminders,
                      if: :saved_change_to_end_date?

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank?

    if end_date < start_date
      errors.add(:end_date, :before_start_date)
    end
  end

  def remove_unread_reminders
    Notification.where(
      medication_course_id: id,
      read: false
    ).destroy_all
  end
end