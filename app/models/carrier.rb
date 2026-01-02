class Carrier < ApplicationRecord
  # Associations
  belongs_to :brand
  has_many :campaign_steps, dependent: :restrict_with_error
  has_many :interaction_logs, dependent: :restrict_with_error

  # Enums
  enum channel: { sms: 'sms', whatsapp: 'whatsapp' }

  # Validations
  validates :name, presence: true, uniqueness: { scope: :brand_id }
  validates :channel, presence: true, inclusion: { in: channels.keys }
  validates :configuration, presence: true

  # Instance methods
  def send_message(to, body, media = nil)
    raise NotImplementedError, "Subclass must implement send_message"
  end
end
