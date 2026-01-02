class CampaignEnrollmentJob < ApplicationJob
  queue_as :default

  def perform(contact_id, contact_list_id)
    contact = Contact.find(contact_id)
    contact_list = ContactList.find(contact_list_id)

    CampaignEnrollmentService.new(
      contact: contact,
      contact_list: contact_list
    ).call
  end
end
