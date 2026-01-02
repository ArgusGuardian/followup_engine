class Template < ApplicationRecord
  # Associations
  belongs_to :brand
  has_many :campaign_steps, dependent: :restrict_with_error

  # Enums
  enum message_type: { sms: 'sms', whatsapp: 'whatsapp' }

  # Validations
  validates :name, presence: true
  validates :content, presence: true
  validates :message_type, presence: true, inclusion: { in: message_types.keys }
end
