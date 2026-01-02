module Api
  module V1
    class ContactListsController < ApplicationController
      before_action :set_contact_list, only: [:show]

      # GET /api/v1/contact_lists
      def index
        lists = current_brand.contact_lists.order(created_at: :desc)
        
        render_success(
          lists.map do |list|
            {
              id: list.id,
              name: list.name,
              contact_count: list.contacts.count,
              created_at: list.created_at,
              updated_at: list.updated_at
            }
          end
        )
      end

      # POST /api/v1/contact_lists
      def create
        list = current_brand.contact_lists.new(contact_list_params)
        
        if list.save
          render_success({
            id: list.id,
            name: list.name,
            contact_count: 0,
            created_at: list.created_at,
            updated_at: list.updated_at
          }, status: :created)
        else
          render_error("Failed to create contact list", errors: list.errors.full_messages)
        end
      end

      # GET /api/v1/contact_lists/:id
      def show
        render_success({
          id: @contact_list.id,
          name: @contact_list.name,
          contact_count: @contact_list.contacts.count,
          created_at: @contact_list.created_at,
          updated_at: @contact_list.updated_at,
          contacts: @contact_list.contacts.limit(100).map do |contact|
            {
              id: contact.id,
              phone_number: contact.phone_number,
              first_name: contact.first_name,
              last_name: contact.last_name,
              email: contact.email
            }
          end
        })
      end

      private

      def set_contact_list
        @contact_list = current_brand.contact_lists.find(params[:id])
      end

      def contact_list_params
        params.require(:contact_list).permit(:name)
      end
    end
  end
end
