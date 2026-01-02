class BrandsController < ApplicationController
  before_action :set_brand, only: [:show, :edit, :update]

  def index
    @brands = Brand.all.order(:name)
  end

  def show
    @stats = {
      total_contacts: @brand.contacts.count,
      active_campaigns: @brand.campaigns.active.count,
      total_lists: @brand.contact_lists.count,
      total_carriers: @brand.carriers.count,
      total_templates: @brand.templates.count
    }
  end

  def new
    @brand = Brand.new
  end

  def create
    @brand = Brand.new(brand_params)
    
    if @brand.save
      redirect_to brand_path(@brand), notice: 'Brand created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @brand.update(brand_params)
      redirect_to brand_path(@brand), notice: 'Brand updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_brand
    @brand = Brand.find(params[:id])
  end

  def brand_params
    params.require(:brand).permit(:name, :timezone)
  end
end
