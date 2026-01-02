class TemplatesController < ApplicationController
  before_action :set_brand
  before_action :set_template, only: [:show, :edit, :update, :destroy]

  def index
    @templates = @brand.templates.order(:name)
  end

  def show
  end

  def new
    @template = @brand.templates.new
  end

  def create
    @template = @brand.templates.new(template_params)
    
    if @template.save
      redirect_to templates_path, notice: 'Template created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @template.update(template_params)
      redirect_to templates_path, notice: 'Template updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @template.destroy
    redirect_to templates_path, notice: 'Template deleted successfully.'
  end

  private

  def set_template
    @template = @brand.templates.find(params[:id])
  end

  def template_params
    params.require(:template).permit(:name, :content, :media_url, :message_type)
  end
end
