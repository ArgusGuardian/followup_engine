class CampaignsController < ApplicationController
  before_action :set_brand
  before_action :set_campaign, only: [:show, :edit, :update, :toggle_status]

  def index
    @campaigns = @brand.campaigns.order(created_at: :desc).page(params[:page])
  end

  def show
    @steps = @campaign.campaign_steps.order(:step_order)
    @enrollments = @campaign.workflow_enrollments.order(created_at: :desc).limit(10)
  end

  def new
    @campaign = @brand.campaigns.new
    @campaign.campaign_steps.build # Start with one step
    @templates = @brand.templates
    @carriers = @brand.carriers
  end

  def create
    @campaign = @brand.campaigns.new(campaign_params)
    
    if @campaign.save
      redirect_to campaign_path(@campaign), notice: 'Campaign created successfully.'
    else
      @templates = @brand.templates
      @carriers = @brand.carriers
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @templates = @brand.templates
    @carriers = @brand.carriers
  end

  def update
    if @campaign.update(campaign_params)
      redirect_to campaign_path(@campaign), notice: 'Campaign updated successfully.'
    else
      @templates = @brand.templates
      @carriers = @brand.carriers
      render :edit, status: :unprocessable_entity
    end
  end

  def toggle_status
    new_status = @campaign.active? ? 'paused' : 'active'
    
    if @campaign.update(status: new_status)
      redirect_to campaign_path(@campaign), notice: "Campaign #{new_status}."
    else
      redirect_to campaign_path(@campaign), alert: 'Failed to update campaign status.'
    end
  end

  private

  def set_campaign
    @campaign = @brand.campaigns.find(params[:id])
  end

  def campaign_params
    params.require(:campaign).permit(
      :name, 
      :trigger_source_list_id,
      campaign_steps_attributes: [:id, :template_id, :carrier_id, :delay_value, :delay_unit, :_destroy]
    )
  end
end
