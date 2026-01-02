class ContactList < ApplicationRecord
  # Associations
  belongs_to :brand
  has_many :list_memberships, dependent: :destroy
  has_many :contacts, through: :list_memberships
  has_many :campaigns, foreign_key: :trigger_source_list_id, dependent: :nullify

  # Validations
  validates :name, presence: true, uniqueness: { scope: :brand_id }
end
