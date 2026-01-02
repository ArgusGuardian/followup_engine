class Brand < ApplicationRecord
  # Associations
  has_many :contacts, dependent: :destroy
  has_many :carriers, dependent: :destroy
  has_many :campaigns, dependent: :destroy
  has_many :templates, dependent: :destroy
  has_many :contact_lists, dependent: :destroy
  has_many :interaction_logs, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: true
  validates :timezone, presence: true
end
