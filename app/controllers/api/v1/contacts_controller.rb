module Api
  module V1
    class ContactsController < ApplicationController
      # POST /api/v1/contacts
      def create
        contact = current_brand.contacts.new(contact_params)
        
        if contact.save
          # Optionally add to list if list_id provided
          if params[:list_id].present?
            list = current_brand.contact_lists.find(params[:list_id])
            list.list_memberships.create!(contact: contact)
          end

          render_success({
            id: contact.id,
            phone_number: contact.phone_number,
            first_name: contact.first_name,
            last_name: contact.last_name,
            email: contact.email,
            created_at: contact.created_at
          }, status: :created)
        else
          render_error("Failed to create contact", errors: contact.errors.full_messages)
        end
      end

      # POST /api/v1/contacts/import
      def import
        unless params[:file].present?
          return render_error("CSV file is required", status: :bad_request)
        end

        unless params[:list_id].present?
          return render_error("list_id is required", status: :bad_request)
        end

        list = current_brand.contact_lists.find(params[:list_id])
        csv_file = params[:file].tempfile.path

        service = ContactImportService.new(
          brand: current_brand,
          contact_list: list,
          csv_file: csv_file
        )

        result = service.call

        if result[:success]
          render_success({
            message: "Contacts imported successfully",
            imported: result[:imported],
            updated: result[:updated],
            failed: result[:failed],
            errors: result[:errors]
          })
        else
          render_error("Import completed with errors", errors: result[:errors])
        end
      rescue StandardError => e
        render_error("Import failed: #{e.message}", status: :internal_server_error)
      end

      private

      def contact_params
        params.require(:contact).permit(:phone_number, :first_name, :last_name, :email)
      end
    end
  end
end
