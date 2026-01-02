class DashboardController < ApplicationController
  def index
    @brand = Brand.first
    @stats = {
      total_contacts: Contact.count,
      active_campaigns: Campaign.active.count,
      total_lists: ContactList.count,
      pending_workflows: WorkflowEnrollment.pending.count
    }
  end
end
