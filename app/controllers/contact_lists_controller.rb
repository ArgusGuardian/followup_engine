class ContactListsController < ApplicationController
  before_action :set_brand
  before_action :set_contact_list, only: [:show, :import_contacts, :destroy]

  def index
    @contact_lists = @brand.contact_lists.page(params[:page])
  end

  def show
    @contacts = @contact_list.contacts.page(params[:page]).per(20)
  end

  def new
    @contact_list = @brand.contact_lists.new
  end

  def create
    @contact_list = @brand.contact_lists.new(contact_list_params)
    
    if @contact_list.save
      redirect_to contact_list_path(@contact_list), notice: 'Contact list created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def import_contacts
    unless params[:csv_file].present?
      redirect_to contact_list_path(@contact_list), alert: 'Please select a CSV file.'
      return
    end

    result = ContactImportService.import(
      csv_file: params[:csv_file].tempfile,
      brand_id: @brand.id,
      list_id: @contact_list.id
    )

    if result[:success]
      redirect_to contact_list_path(@contact_list), notice: "Successfully imported #{result[:imported]} contacts."
    else
      redirect_to contact_list_path(@contact_list), alert: "Import failed: #{result[:errors].first[:error] rescue 'Unknown error'}"
    end
  end

  def destroy
    # Check if there are any active or paused campaigns using this list
    active_or_paused_campaigns = @contact_list.campaigns.where(status: ['active', 'paused'])
    
    if active_or_paused_campaigns.any?
      redirect_to contact_lists_path, alert: "Cannot delete list. It is used by #{active_or_paused_campaigns.count} active or paused campaign(s). Please archive or delete those campaigns first."
      return
    end
    
    # Delete draft and archived campaigns associated with this list
    deletable_campaigns_count = @contact_list.campaigns.where(status: ['draft', 'archived']).count
    @contact_list.campaigns.where(status: ['draft', 'archived']).destroy_all
    
    # Now delete the list
    @contact_list.destroy
    
    message = "Contact list deleted successfully."
    message += " #{deletable_campaigns_count} campaign(s) also deleted." if deletable_campaigns_count > 0
    
    redirect_to contact_lists_path, notice: message
  end

  private

  def set_contact_list
    @contact_list = @brand.contact_lists.find(params[:id])
  end

  def contact_list_params
    params.require(:contact_list).permit(:name, :description)
  end
end
