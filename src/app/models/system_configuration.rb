class SystemConfiguration < ApplicationRecord
  validates :name, presence: true, uniqueness: true

  validate :validate_configuration_value

  validates :name, length: { maximum: 150 }, allow_blank: true
  validates :description, length: { maximum: 100 }

  private

  def validate_configuration_value
    case name
    when "vaccination_reminder_days"
      validate_integer_range(0, 365)
    when "event_check_interval_minutes"
      validate_integer_range(1, 60)
    when "email_notifications_enabled"
      errors.add(:value, "jābūt true vai false") unless %w[true false].include?(value)
    end
  end

  def validate_integer_range(min, max)
    number = Integer(value, exception: false)

    if number.nil? || number < min || (max && number > max)
      errors.add(:value, "jābūt veselam skaitlim no #{min} līdz #{max || 'bez ierobežojuma'}")
    end
  end
end