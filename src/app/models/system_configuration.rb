class SystemConfiguration < ApplicationRecord
  validates :name, presence: true, uniqueness: true
end