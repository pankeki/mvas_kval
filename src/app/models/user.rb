class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, inclusion: { in: %w[owner admin] }

  has_many :pets, dependent: :destroy
  has_many :notifications, dependent: :destroy

  def admin?
    role == "admin"
  end
end