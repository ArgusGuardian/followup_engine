# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create a demo brand
brand = Brand.find_or_create_by!(name: "Demo Brand") do |b|
  b.timezone = "UTC"
end

puts "✓ Created Brand: #{brand.name}"

# Create WhatsApp carrier
whatsapp_carrier = brand.carriers.find_or_create_by!(name: "Demo WhatsApp") do |c|
  c.channel = "whatsapp"
  c.configuration = {
    base_url: ENV.fetch("WAHA_BASE_URL", "https://waha.example.com"),
    session_name: "demo_session",
    api_key: "demo_api_key"
  }
end

puts "✓ Created WhatsApp Carrier: #{whatsapp_carrier.name}"

# Create SMS carrier
sms_carrier = brand.carriers.find_or_create_by!(name: "Demo SMS") do |c|
  c.channel = "sms"
  c.configuration = {
    gateway_url: ENV.fetch("SMS_GATEWAY_URL", "https://sms.example.com/api/send"),
    api_key: "demo_api_key",
    sender_id: "DEMO"
  }
end

puts "✓ Created SMS Carrier: #{sms_carrier.name}"

# Create templates
welcome_template = brand.templates.find_or_create_by!(name: "Welcome Message") do |t|
  t.content = "Welcome! 👋 Thanks for joining our service. We're excited to have you on board!"
  t.message_type = "whatsapp"
end

puts "✓ Created Template: #{welcome_template.name}"

followup_template = brand.templates.find_or_create_by!(name: "Follow-up Message") do |t|
  t.content = "Hey! How are you enjoying our service so far? Let us know if you have any questions."
  t.message_type = "whatsapp"
end

puts "✓ Created Template: #{followup_template.name}"

reminder_template = brand.templates.find_or_create_by!(name: "Reminder SMS") do |t|
  t.content = "This is a friendly reminder about our service. Reply STOP to unsubscribe."
  t.message_type = "sms"
end

puts "✓ Created Template: #{reminder_template.name}"

# Create contact list
contact_list = brand.contact_lists.find_or_create_by!(name: "New Subscribers")

puts "✓ Created Contact List: #{contact_list.name}"

# Create a demo campaign (initially as draft)
campaign = brand.campaigns.find_or_create_by!(name: "Onboarding Flow") do |c|
  c.trigger_source_list = contact_list
  c.status = "draft"
end

puts "✓ Created Campaign: #{campaign.name}"

# Create campaign steps
unless campaign.steps.exists?
  campaign.steps.create!([
    {
      template: welcome_template,
      carrier: whatsapp_carrier,
      step_order: 1,
      delay_value: 0,
      delay_unit: "minutes"
    },
    {
      template: followup_template,
      carrier: whatsapp_carrier,
      step_order: 2,
      delay_value: 2,
      delay_unit: "days"
    },
    {
      template: reminder_template,
      carrier: sms_carrier,
      step_order: 3,
      delay_value: 7,
      delay_unit: "days"
    }
  ])
  
  puts "✓ Created #{campaign.steps.count} Campaign Steps"
end

# Create some demo contacts
demo_contacts = [
  { phone_number: "+1234567890", first_name: "John", last_name: "Doe", email: "john@example.com" },
  { phone_number: "+0987654321", first_name: "Jane", last_name: "Smith", email: "jane@example.com" },
  { phone_number: "+1122334455", first_name: "Bob", last_name: "Johnson", email: "bob@example.com" }
]

created_contacts = 0
demo_contacts.each do |contact_data|
  contact = brand.contacts.find_or_create_by!(phone_number: contact_data[:phone_number]) do |c|
    c.first_name = contact_data[:first_name]
    c.last_name = contact_data[:last_name]
    c.email = contact_data[:email]
  end
  created_contacts += 1 if contact.persisted?
end

puts "✓ Created #{created_contacts} Demo Contacts"

puts "\n" + "="*80
puts "SEED DATA LOADED SUCCESSFULLY!"
puts "="*80
puts "\nDemo Setup:"
puts "  Brand: #{brand.name}"
puts "  Carriers: #{brand.carriers.count} (WhatsApp, SMS)"
puts "  Templates: #{brand.templates.count}"
puts "  Contacts: #{brand.contacts.count}"
puts "  Campaign: #{campaign.name} (Status: #{campaign.status})"
puts "\nNext Steps:"
puts "  1. Update carrier configurations with real API credentials"
puts "  2. Activate campaign: Campaign.first.update(status: 'active')"
puts "  3. Add contacts to list: ContactList.first.list_memberships.create!(contact: Contact.first)"
puts "="*80
