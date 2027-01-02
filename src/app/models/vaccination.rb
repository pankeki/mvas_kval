class Vaccination < ApplicationRecord
  belongs_to :pet
  belongs_to :vaccine
  belongs_to :vet_visit

  # katram mājdzīvniekam un vakcīnai tikai pēdējā vakcinācija
  scope :latest_per_vaccine, -> {
    where(id: Vaccination.unscoped
                         .select("DISTINCT ON (pet_id, vaccine_id) id")
                         .order(:pet_id, :vaccine_id, vaccination_date: :desc, id: :desc))
  }

  after_update_commit :remove_unread_reminders,
                      if: :saved_change_to_next_vaccination_date?
  before_destroy :remove_unread_reminders

  validates :vaccination_date, presence: true
  validates :clinic, length: { maximum: 150 }, allow_blank: true
  validates :notes, length: { maximum: 1000 }, allow_blank: true

  validate :next_vaccination_date_after_vaccination_date
  validate :done_vaccination_needs_completed_visit

  private

  def next_vaccination_date_after_vaccination_date
    return if vaccination_date.blank? || next_vaccination_date.blank?

    if next_vaccination_date <= vaccination_date
      errors.add(:base, :next_date_not_after_vaccination)
    end
  end

  def remove_unread_reminders
    Notification.where(
      vaccination_id: id,
      read: false
    ).destroy_all
  end

  def done_vaccination_needs_completed_visit
    return if vet_visit.blank? || vaccination_date.blank?

    if vet_visit.visit_date > vaccination_date
      errors.add(
        :base,
        "Veterinārārsta apmeklējuma datums nedrīkst būt vēlāk par vakcinācijas datumu."
      )
    end

    if vaccination_date <= Date.current && vet_visit.status != "Noticis"
      errors.add(
        :base,
        "Veiktu vakcināciju var piesaistīt tikai notikušam apmeklējumam."
      )
    end
  end
end