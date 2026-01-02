module Api
  module V1
    class BrandsController < ApplicationController
      # GET /api/v1/brands/:id
      def show
        brand = Brand.find(params[:id])
        
        render_success({
          id: brand.id,
          name: brand.name,
          timezone: brand.timezone,
          created_at: brand.created_at,
          stats: {
            contacts: brand.contacts.count,
            campaigns: brand.campaigns.count,
            carriers: brand.carriers.count,
            templates: brand.templates.count,
            contact_lists: brand.contact_lists.count
          }
        })
      end
    end
  end
end
