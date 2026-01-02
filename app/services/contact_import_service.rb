require 'csv'

class ContactImportService
  attr_reader :brand, :contact_list, :csv_file, :errors

  def self.import(csv_file:, brand_id:, list_id:)
    brand = Brand.find(brand_id)
    contact_list = ContactList.find(list_id)
    
    service = new(brand: brand, contact_list: contact_list, csv_file: csv_file)
    service.call
  end

  def initialize(brand:, contact_list:, csv_file:)
    @brand = brand
    @contact_list = contact_list
    @csv_file = csv_file
    @errors = []
  end

  def call
    imported_count = 0
    updated_count = 0
    failed_count = 0

    CSV.foreach(csv_file, headers: true, header_converters: :symbol) do |row|
      begin
        contact = import_contact(row)
        
        if contact.new_record? || contact.saved_changes?
          imported_count += 1 if contact.previously_new_record?
          updated_count += 1 unless contact.previously_new_record?
        end

        # Add to list if not already a member
        add_to_list(contact)

      rescue StandardError => e
        failed_count += 1
        @errors << { row: row.to_h, error: e.message }
      end
    end

    {
      success: errors.empty?,
      imported: imported_count,
      updated: updated_count,
      failed: failed_count,
      errors: errors
    }
  end

  private

  def import_contact(row)
    phone_number = row[:phone_number] || row[:phone]
    raise "Phone number is required" if phone_number.blank?

    # Find or initialize contact by phone number (scoped to brand)
    contact = brand.contacts.find_or_initialize_by(phone_number: phone_number)

    # Update attributes
    contact.assign_attributes(
      first_name: row[:first_name] || contact.first_name,
      last_name: row[:last_name] || contact.last_name,
      email: row[:email] || contact.email
    )

    contact.save!
    contact
  end

  def add_to_list(contact)
    # Create list membership if it doesn't exist
    # This will trigger the campaign enrollment via callback
    contact_list.list_memberships.find_or_create_by!(contact: contact)
  end
end
