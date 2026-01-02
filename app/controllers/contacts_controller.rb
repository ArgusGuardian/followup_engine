class ContactsController < ApplicationController
  before_action :set_brand

  def index
    @contacts = @brand.contacts.page(params[:page]).per(20)
  end
end
