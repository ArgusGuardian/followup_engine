class InteractionLog < ApplicationRecord
  # Associations
  belongs_to :brand
  belongs_to :workflow_enrollment
  belongs_to :contact
  belongs_to :carrier

  # Enums
  enum status: { pending: 'pending', sent: 'sent', delivered: 'delivered', read: 'read', failed: 'failed' }

  # Validations
  validates :status, presence: true, inclusion: { in: statuses.keys }
end
