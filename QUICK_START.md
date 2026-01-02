# Follow Engine - Quick Start Guide

## ✅ Project Successfully Built!

The Rails Follow-up Engine has been successfully created with all core components in place.

## 📁 What Was Created

### Database Schema (11 Migrations)
- ✅ UUID extension enabled
- ✅ Brands (multi-tenant root)
- ✅ Carriers (SMS/WhatsApp configs)
- ✅ Templates (message templates)
- ✅ Contact Lists
- ✅ Contacts
- ✅ List Memberships (enrollment trigger)
- ✅ Campaigns (workflow definitions)
- ✅ Campaign Steps (workflow stages)
- ✅ Workflow Enrollments (contact progress tracking)
- ✅ Interaction Logs (delivery tracking)

### Models (10 Files)
- ✅ All associations configured
- ✅ Validations in place
- ✅ Enums for status fields
- ✅ State machine logic in WorkflowEnrollment
- ✅ Callbacks for automatic enrollment

### Services (6 Files)
- ✅ CarrierAdapter - Unified messaging interface
- ✅ WhatsappService - WAHA API integration
- ✅ SmsService - GSM Gateway integration
- ✅ ContactImportService - CSV processing
- ✅ CampaignEnrollmentService - Enrollment logic
- ✅ WorkflowExecutorService - Step execution

### Jobs (2 Files)
- ✅ CampaignEnrollmentJob
- ✅ WorkflowStepExecutorJob

### Demo Data
- ✅ 1 Brand ("Demo Brand")
- ✅ 2 Carriers (WhatsApp + SMS)
- ✅ 3 Templates
- ✅ 1 Contact List
- ✅ 1 Campaign with 3 steps
- ✅ 3 Demo contacts

## 🚀 Getting Started

### 1. Verify Installation

```bash
# Check database
rails db:migrate:status

# Should show 11 "up" migrations
```

### 2. Start Rails Console

```bash
rails console
```

### 3. Explore The Data

```ruby
# Check the demo brand
brand = Brand.first
# => #<Brand id: "...", name: "Demo Brand">

# View carriers
brand.carriers.pluck(:name, :channel)
# => [["Demo WhatsApp", "whatsapp"], ["Demo SMS", "sms"]]

# View campaign
campaign = Campaign.first
campaign.name
# => "Onboarding Flow"

campaign.steps.pluck(:step_order, :delay_value, :delay_unit)
# => [[1, 0, "minutes"], [2, 2, "days"], [3, 7, "days"]]

# View contacts
Contact.pluck(:phone_number, :first_name)
# => [["+1234567890", "John"], ["+0987654321", "Jane"], ["+1122334455", "Bob"]]
```

## 🧪 Testing The Workflow

### Option 1: Manual Enrollment

```ruby
# Get references
brand = Brand.first
list = ContactList.first
contact = Contact.first
campaign = Campaign.first

# IMPORTANT: Activate the campaign first
campaign.update!(status: 'active')

# Add contact to list (triggers enrollment)
list.list_memberships.create!(contact: contact)

# Check enrollment
enrollment = WorkflowEnrollment.last
enrollment.status      # => "pending" or "active"
enrollment.current_step # => nil (before first step) or CampaignStep instance
enrollment.next_execution_at # => timestamp for next execution

# Check interaction logs
InteractionLog.all
```

### Option 2: CSV Import

```ruby
# Use the sample CSV file
brand = Brand.first
list = ContactList.first

service = ContactImportService.new(
  brand: brand,
  contact_list: list,
  csv_file: Rails.root.join('sample_contacts.csv')
)

result = service.call
# => {
#   success: true,
#   imported: 5,
#   updated: 0,
#   failed: 0,
#   errors: []
# }

# Check enrollments
WorkflowEnrollment.count # Should show enrollments if campaign is active
```

## 🔧 Configuration

### Update Carrier Credentials

```ruby
# WhatsApp (WAHA)
carrier = Carrier.find_by(channel: 'whatsapp')
carrier.update!(
  configuration: {
    base_url: 'https://your-waha-instance.com',
    session_name: 'your_session',
    api_key: 'your_api_key'
  }
)

# SMS
carrier = Carrier.find_by(channel: 'sms')
carrier.update!(
  configuration: {
    gateway_url: 'https://your-sms-gateway.com/api/send',
    api_key: 'your_api_key',
    sender_id: 'YOUR_BRAND'
  }
)
```

## 📊 Monitoring Workflows

### Check Enrollment Status

```ruby
# All enrollments
WorkflowEnrollment.group(:status).count
# => {"pending"=>5, "active"=>3, "completed"=>10}

# Ready for execution
WorkflowEnrollment.ready_for_execution.count

# Failed enrollments
WorkflowEnrollment.failed.pluck(:contact_id, :failure_reason)
```

### Check Delivery Status

```ruby
# Interaction logs by status
InteractionLog.group(:status).count
# => {"sent"=>15, "delivered"=>12, "failed"=>1}

# Recent interactions
InteractionLog.order(created_at: :desc).limit(10).pluck(
  :contact_id, :status, :sent_at
)
```

## 🏗️ Next Steps

### Phase 1: Core Setup ✅ COMPLETE
- [x] Database schema
- [x] Models and associations
- [x] Services layer
- [x] Background jobs
- [x] Seed data

### Phase 2: API Layer (Recommended Next)
```bash
# Generate API controllers
rails generate controller Api::V1::Brands
rails generate controller Api::V1::Campaigns
rails generate controller Api::V1::Contacts
rails generate controller Api::V1::ContactImports
```

### Phase 3: Background Processing
Once Ruby compatibility is resolved:
- Uncomment Sidekiq in Gemfile
- Add Sidekiq initializer
- Update Active Job adapter config
- Start Sidekiq worker: `bundle exec sidekiq`

### Phase 4: Webhook Endpoints
```ruby
# For delivery status updates
rails generate controller Webhooks::Waha
rails generate controller Webhooks::Sms
```

### Phase 5: Advanced Features
- Conditional branching
- Template variable interpolation
- Scheduled sending windows
- Analytics dashboard
- Export capabilities

## 🔍 Troubleshooting

### Check Logs
```bash
# Development log
tail -f log/development.log

# In console, enable SQL logging
ActiveRecord::Base.logger = Logger.new(STDOUT)
```

### Database Console
```bash
# PostgreSQL console
rails dbconsole

# Quick queries
SELECT count(*) FROM brands;
SELECT name, status FROM campaigns;
SELECT status, count(*) FROM workflow_enrollments GROUP BY status;
```

### Reset Database (⚠️ Destroys all data)
```bash
rails db:drop db:create db:migrate db:seed
```

## 📚 Key Files Reference

### Models
- `app/models/brand.rb` - Multi-tenant root
- `app/models/campaign.rb` - Workflow definition
- `app/models/workflow_enrollment.rb` - Progress tracker (⭐ Core logic)

### Services
- `app/services/carrier_adapter.rb` - Messaging abstraction
- `app/services/contact_import_service.rb` - CSV import
- `app/services/workflow_executor_service.rb` - Step execution

### Migrations
- `db/migrate/` - All 11 migration files
- `db/schema.rb` - Current database structure

### Documentation
- `PROJECT_README.md` - Complete project documentation
- `.github/instructions/instructions.md` - Original requirements

## 🎯 Common Tasks

### Create a New Campaign

```ruby
brand = Brand.first

# 1. Create templates
template1 = brand.templates.create!(
  name: "Intro",
  content: "Hi! Welcome to our service.",
  message_type: "whatsapp"
)

template2 = brand.templates.create!(
  name: "Follow-up",
  content: "Just checking in!",
  message_type: "sms"
)

# 2. Get or create list
list = brand.contact_lists.find_or_create_by!(name: "VIP Customers")

# 3. Create campaign
campaign = brand.campaigns.create!(
  name: "VIP Onboarding",
  trigger_source_list: list,
  status: "active"
)

# 4. Add steps
carrier_wa = brand.carriers.find_by(channel: 'whatsapp')
carrier_sms = brand.carriers.find_by(channel: 'sms')

campaign.steps.create!([
  {
    template: template1,
    carrier: carrier_wa,
    step_order: 1,
    delay_value: 0,
    delay_unit: "minutes"
  },
  {
    template: template2,
    carrier: carrier_sms,
    step_order: 2,
    delay_value: 1,
    delay_unit: "hours"
  }
])
```

### Process Pending Jobs Manually

```ruby
# Get next ready enrollment
enrollment = WorkflowEnrollment.ready_for_execution.first

# Execute it
WorkflowExecutorService.new(enrollment).call

# Or via job
WorkflowStepExecutorJob.perform_now(enrollment.id)
```

## 🆘 Need Help?

1. Review `PROJECT_README.md` for detailed documentation
2. Check the original requirements in `.github/instructions/instructions.md`
3. Rails guides: https://guides.rubyonrails.org/
4. PostgreSQL docs: https://www.postgresql.org/docs/

---

**🎉 Congratulations! Your Follow Engine is ready to use!**

Start by activating the demo campaign and adding contacts to test the workflow:
```ruby
Campaign.first.update!(status: 'active')
ContactList.first.list_memberships.create!(contact: Contact.first)
```
