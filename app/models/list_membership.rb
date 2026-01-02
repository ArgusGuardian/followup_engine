class ListMembership < ApplicationRecord
  # Associations
  belongs_to :contact_list
  belongs_to :contact

  # Validations
  validates :contact_id, uniqueness: { scope: :contact_list_id }

  # Callbacks
  after_create :trigger_campaign_enrollment

  private

  def trigger_campaign_enrollment
    # Enqueue job to check for active campaigns watching this list
    CampaignEnrollmentJob.perform_later(contact.id, contact_list.id)
  end
end
