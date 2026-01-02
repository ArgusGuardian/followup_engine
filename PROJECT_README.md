# Follow Engine - Multi-Tenant Drip Automation Platform

A powerful Rails-based automation platform for managing multi-channel (SMS & WhatsApp) follow-up campaigns. Built with Rails 7.1, PostgreSQL, and designed for scalability.

## 🏗️ Architecture Overview

Follow Engine is a **Drip Automation Engine** that enables brands to:
- Manage contacts across multiple lists
- Create linear workflow campaigns triggered by list membership
- Send automated messages via SMS and WhatsApp
- Track delivery status and campaign performance

### Core Concept

Unlike simple broadcast tools, Follow Engine implements:
- **Trigger-based workflows**: Campaigns activate when contacts join a list (`ON_LIST_ENTRY`)
- **Relative timing**: Each step executes based on the contact's progress (e.g., "2 days after Step 1")
- **Background processing**: Heavy use of Active Job for scheduling and execution
- **Multi-tenancy**: Complete isolation per brand

## 📊 Data Model

### Organization & Assets
- **Brand**: Multi-tenant root entity
- **Carrier**: Channel configuration (SMS/WhatsApp) with JSONB config storage
- **Template**: Message templates with media support

### Audience Management
- **ContactList**: Named groups of contacts
- **Contact**: Individual contact records (phone, email, metadata)
- **ListMembership**: Join table triggering campaign enrollment

### Workflow Engine
- **Campaign**: Workflow definition linked to a trigger list
- **CampaignStep**: Ordered steps with carrier, template, and delay configuration
- **WorkflowEnrollment**: State machine tracking contact progress through campaigns
- **InteractionLog**: Delivery tracking and reporting

## 🚀 Getting Started

### Prerequisites

- Ruby 3.3.0+
- PostgreSQL 18+
- Redis (for background jobs when Sidekiq is enabled)

### Installation

1. **Clone and setup**
```bash
cd /home/argus/Projects/Follow_engine
bundle install
```

2. **Database setup**
```bash
# Create databases
rails db:create

# Run migrations
rails db:migrate
```

3. **Start the server**
```bash
rails server
```

### Database Schema

All tables use UUID primary keys for better scalability and security. The schema includes:

- **pgcrypto extension** enabled for UUID generation
- **JSONB columns** for flexible carrier configurations
- **Foreign keys** with proper cascading
- **Strategic indexes** on frequently queried columns

## 🔧 Key Components

### Models

#### Brand
Multi-tenant root entity. All records belong to a brand.

```ruby
brand = Brand.create!(name: "Acme Corp", timezone: "America/New_York")
```

#### Carrier
Abstracts SMS and WhatsApp sending with JSONB configuration.

```ruby
# WhatsApp via WAHA
carrier = brand.carriers.create!(
  name: "Main WhatsApp",
  channel: "whatsapp",
  configuration: {
    base_url: "https://waha.example.com",
    session_name: "main_session",
    api_key: "secret_key"
  }
)

# SMS via GSM Gateway
sms_carrier = brand.carriers.create!(
  name: "Alerts SMS",
  channel: "sms",
  configuration: {
    gateway_url: "https://sms.example.com/api/send",
    api_key: "api_key",
    sender_id: "ACME"
  }
)
```

#### Campaign
Defines a workflow triggered by list membership.

```ruby
campaign = brand.campaigns.create!(
  name: "Welcome Series",
  trigger_source_list: contact_list,
  status: "active"
)

# Add steps
campaign.steps.create!(
  template: welcome_template,
  carrier: whatsapp_carrier,
  step_order: 1,
  delay_value: 0,
  delay_unit: "minutes"
)

campaign.steps.create!(
  template: followup_template,
  carrier: whatsapp_carrier,
  step_order: 2,
  delay_value: 2,
  delay_unit: "days"
)
```

### Services

#### ContactImportService
Handles CSV imports with automatic campaign enrollment.

```ruby
service = ContactImportService.new(
  brand: brand,
  contact_list: list,
  csv_file: "path/to/contacts.csv"
)

result = service.call
# => { success: true, imported: 150, updated: 10, failed: 0, errors: [] }
```

**CSV Format:**
```csv
phone_number,first_name,last_name,email
+1234567890,John,Doe,john@example.com
+0987654321,Jane,Smith,jane@example.com
```

#### CampaignEnrollmentService
Enrolls contacts in active campaigns watching their lists.

```ruby
service = CampaignEnrollmentService.new(
  contact: contact,
  contact_list: contact_list
)
service.call
# Creates WorkflowEnrollments for all active campaigns
```

#### WorkflowExecutorService
Processes individual workflow steps.

```ruby
service = WorkflowExecutorService.new(enrollment)
service.call
# Sends message, logs interaction, schedules next step
```

#### CarrierAdapter
Unified interface for multi-channel messaging.

```ruby
adapter = CarrierAdapter.new(carrier)
result = adapter.send(
  to: "+1234567890",
  body: "Hello from Follow Engine!",
  media: "https://example.com/file.pdf" # optional, WhatsApp only
)
```

### Jobs

#### CampaignEnrollmentJob
Triggered when contacts join lists.

```ruby
CampaignEnrollmentJob.perform_later(contact.id, contact_list.id)
```

#### WorkflowStepExecutorJob
Executes workflow steps at scheduled times.

```ruby
WorkflowStepExecutorJob.set(wait_until: 2.days.from_now)
  .perform_later(enrollment.id)
```

## 🔄 Workflow Logic

### Enrollment Flow

1. **Contact added to list** → `ListMembership` created
2. **After-create callback** → `CampaignEnrollmentJob` enqueued
3. **Job checks** → Active campaigns watching this list
4. **Creates enrollments** → One per active campaign
5. **Schedules execution** → `WorkflowStepExecutorJob` for first step

### Step Execution Flow

1. **Job runs** → `WorkflowExecutorService` called
2. **Determines next step** → Based on current_step
3. **Sends message** → Via `CarrierAdapter`
4. **Logs interaction** → Creates `InteractionLog`
5. **Updates enrollment** → Sets next_execution_at
6. **Schedules next job** → For next step with delay

### State Machine (WorkflowEnrollment)

- **pending**: Created, not started
- **active**: Currently progressing through steps
- **completed**: All steps finished successfully
- **failed**: Error occurred, workflow stopped
- **cancelled**: Manually stopped

## 📱 Carrier Integration

### WhatsApp (WAHA)

Follow Engine integrates with [WAHA](https://waha.devlike.pro/) for WhatsApp messaging.

**Configuration:**
```ruby
{
  base_url: "https://waha.yourdomain.com",
  session_name: "your_session",
  api_key: "optional_api_key"
}
```

**Supports:**
- Text messages
- File attachments (PDF, images)
- Delivery status webhooks (implement `Webhooks::WahaController`)

### SMS (GSM Gateway)

Generic SMS gateway integration.

**Configuration:**
```ruby
{
  gateway_url: "https://gateway.example.com/api/send",
  api_key: "your_api_key",
  sender_id: "BRAND_NAME"
}
```

## 🎯 Usage Examples

### Complete Workflow Setup

```ruby
# 1. Create brand
brand = Brand.create!(name: "Acme Corp", timezone: "UTC")

# 2. Create carriers
wa_carrier = brand.carriers.create!(
  name: "Main WhatsApp",
  channel: "whatsapp",
  configuration: { base_url: "...", session_name: "..." }
)

# 3. Create templates
template1 = brand.templates.create!(
  name: "Welcome Message",
  content: "Welcome {{first_name}}! Thanks for joining.",
  message_type: "whatsapp"
)

template2 = brand.templates.create!(
  name: "Follow-up",
  content: "How are you enjoying our service?",
  message_type: "whatsapp",
  media_url: "https://example.com/guide.pdf"
)

# 4. Create contact list
list = brand.contact_lists.create!(name: "New Customers")

# 5. Create campaign
campaign = brand.campaigns.create!(
  name: "Onboarding Flow",
  trigger_source_list: list,
  status: "active"
)

# 6. Add steps
campaign.steps.create!([
  {
    template: template1,
    carrier: wa_carrier,
    step_order: 1,
    delay_value: 0,
    delay_unit: "minutes"
  },
  {
    template: template2,
    carrier: wa_carrier,
    step_order: 2,
    delay_value: 3,
    delay_unit: "days"
  }
])

# 7. Import contacts (triggers enrollment automatically)
ContactImportService.new(
  brand: brand,
  contact_list: list,
  csv_file: "contacts.csv"
).call
```

### Manual Contact Enrollment

```ruby
# Create contact
contact = brand.contacts.create!(
  phone_number: "+1234567890",
  first_name: "John",
  last_name: "Doe"
)

# Add to list (triggers campaign enrollment via callback)
list.list_memberships.create!(contact: contact)

# Or manually enroll
CampaignEnrollmentService.new(
  contact: contact,
  contact_list: list
).call
```

## 🔒 Important Features

### Idempotency
- Contacts can't be enrolled twice in the same campaign
- Completed enrollments are not restarted
- Phone numbers are unique per brand

### Failure Handling
- Failed sends mark enrollment as `failed`
- `failure_reason` stored for debugging
- Workflow stops on failure (admin notification recommended)

### Campaign Updates
- Editing steps affects new contacts only
- Current enrollments use step definitions at enrollment time
- To update existing: archive campaign, create new one

## 🚧 Future Enhancements

### Phase 5: Advanced Features (Planned)
- Conditional branching (A/B testing)
- Custom field interpolation in templates
- Scheduled sending windows ("Do not disturb" times)
- Webhook endpoints for delivery status
- SMS delivery report polling job
- Admin notification system
- Campaign analytics dashboard

## 📁 Project Structure

```
app/
├── models/
│   ├── brand.rb                 # Multi-tenant root
│   ├── carrier.rb              # Channel abstraction
│   ├── template.rb             # Message templates
│   ├── contact_list.rb         # Contact groups
│   ├── contact.rb              # Individual contacts
│   ├── list_membership.rb      # Trigger point for enrollments
│   ├── campaign.rb             # Workflow definitions
│   ├── campaign_step.rb        # Individual workflow steps
│   ├── workflow_enrollment.rb  # Contact progress tracker
│   └── interaction_log.rb      # Delivery tracking
├── services/
│   ├── carrier_adapter.rb      # Unified messaging interface
│   ├── whatsapp_service.rb     # WAHA integration
│   ├── sms_service.rb          # SMS gateway integration
│   ├── contact_import_service.rb # CSV processing
│   ├── campaign_enrollment_service.rb # Enrollment logic
│   └── workflow_executor_service.rb # Step execution
└── jobs/
    ├── campaign_enrollment_job.rb # Enrollment background job
    └── workflow_step_executor_job.rb # Step execution job

db/
└── migrate/
    ├── 20260102000001_enable_pgcrypto_extension.rb
    ├── 20260102000002_create_brands.rb
    ├── 20260102000003_create_carriers.rb
    ├── 20260102000004_create_templates.rb
    ├── 20260102000005_create_contact_lists.rb
    ├── 20260102000006_create_contacts.rb
    ├── 20260102000007_create_list_memberships.rb
    ├── 20260102000008_create_campaigns.rb
    ├── 20260102000009_create_campaign_steps.rb
    ├── 20260102000010_create_workflow_enrollments.rb
    └── 20260102000011_create_interaction_logs.rb
```

## 🧪 Testing

The project is set up with RSpec. To add tests:

```bash
# Generate spec files
rails generate rspec:model Brand
rails generate rspec:service ContactImportService

# Run tests
bundle exec rspec
```

## 📝 Environment Variables

Create a `.env` file:

```bash
# Database
DATABASE_URL=postgresql://localhost/follow_engine_development

# Redis (when Sidekiq is enabled)
REDIS_URL=redis://localhost:6379/0

# Optional: Default carrier configurations
WAHA_BASE_URL=https://waha.yourdomain.com
DEFAULT_SMS_GATEWAY=https://sms.gateway.com/api
```

## 🤝 Contributing

This is a custom business application. Internal contributions should follow:

1. Create feature branch
2. Write tests
3. Update documentation
4. Submit pull request

## 📄 License

Proprietary - Internal Use Only

## 🆘 Support

For issues or questions:
- Check logs: `tail -f log/development.log`
- Rails console: `rails console`
- Database console: `rails dbconsole`

---

**Built with ❤️ using Ruby on Rails 7.1**
