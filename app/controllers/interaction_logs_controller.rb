class InteractionLogsController < ApplicationController
  def index
    @brand = Brand.first
    @interaction_logs = InteractionLog.includes(:brand, :contact, :carrier, workflow_enrollment: :campaign)
                                      .order(sent_at: :desc)
                                      .limit(20)
    
    # Search functionality
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @interaction_logs = @interaction_logs.joins(:contact)
                                          .where("contacts.phone_number ILIKE ? OR contacts.first_name ILIKE ? OR contacts.last_name ILIKE ?", 
                                                 search_term, search_term, search_term)
    end
    
    # Filter by status
    if params[:status].present?
      @interaction_logs = @interaction_logs.where(status: params[:status])
    end
  end
  
  def show
    @interaction_log = InteractionLog.find(params[:id])
  end
end
