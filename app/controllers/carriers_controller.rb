class CarriersController < ApplicationController
  before_action :set_brand
  before_action :set_carrier, only: [:show, :edit, :update, :destroy]

  def index
    @carriers = @brand.carriers.order(:name)
  end

  def show
  end

  def new
    @carrier = @brand.carriers.new
  end

  def create
    @carrier = @brand.carriers.new(carrier_params)
    
    if @carrier.save
      redirect_to carriers_path, notice: 'Carrier created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @carrier.update(carrier_params)
      redirect_to carriers_path, notice: 'Carrier updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @carrier.destroy
    redirect_to carriers_path, notice: 'Carrier deleted successfully.'
  end

  private

  def set_carrier
    @carrier = @brand.carriers.find(params[:id])
  end

  def carrier_params
    params.require(:carrier).permit(:name, :channel, configuration: [:base_url, :session_name, :api_key, :gateway_url, :sender_id])
  end
end
