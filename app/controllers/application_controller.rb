class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception

  protected

  def set_brand
    @brand = Brand.first
    
    if @brand.nil?
      redirect_to new_brand_path, alert: 'Please create a brand first.'
    end
  end
end
