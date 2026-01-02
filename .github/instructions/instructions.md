---
applyTo: '**'
---

### I. Database Schema (The Foundation)

We will use **PostgreSQL**. The use of `JSONB` columns is crucial here for the Carrier configurations (WAHA vs. GSM) to keep the table structure clean.

#### 1. Organization & Assets

* **brands**
* `id`: UUID
* `name`: String
* `timezone`: String (Crucial for scheduling "Do not disturb" times later)


* **carriers**
* `id`: UUID
* `brand_id`: FK
* `name`: String (e.g., "Marketing WhatsApp", "Alerts SMS")
* `channel`: Enum (sms, whatsapp)
* `configuration`: **JSONB** (Stores API Key, WAHA Base URL, Session Name, or GSM Gateway IP)


* **templates**
* `id`: UUID
* `brand_id`: FK
* `name`: String
* `content`: Text
* `media_url`: String (Nullable, for PDF/Image)
* `message_type`: Enum (sms, whatsapp)



#### 2. Audience Data

* **contact_lists**
* `id`: UUID
* `brand_id`: FK
* `name`: String


* **contacts**
* `id`: UUID
* `brand_id`: FK
* `phone_number`: String (Indexed, Unique Scope: Brand)
* `first_name`: String
* `last_name`: String
* `email`: String
* `created_at`, `updated_at`


* **list_memberships** (Join Table)
* `contact_list_id`: FK
* `contact_id`: FK
* *Index on both for fast lookups.*



#### 3. Workflow Engine (The Core)

* **campaigns**
* `id`: UUID
* `brand_id`: FK
* `name`: String
* `status`: Enum (draft, active, paused, archived)
* `trigger_source_list_id`: FK (The list being watched)


* **campaign_steps**
* `id`: UUID
* `campaign_id`: FK
* `template_id`: FK
* `carrier_id`: FK (Which specific carrier sends this step)
* `step_order`: Integer (1, 2, 3...)
* `delay_value`: Integer (e.g., 2)
* `delay_unit`: Enum (minutes, hours, days)


* **workflow_enrollments** (The State Machine)
* `id`: UUID
* `campaign_id`: FK
* `contact_id`: FK
* `current_step_id`: FK (Nullable - Null means not started)
* `status`: Enum (pending, active, completed, failed, cancelled)
* `next_execution_at`: DateTime (When the job queue should pick this up)
* `failure_reason`: Text



#### 4. Reporting

* **interaction_logs**
* `id`: UUID
* `brand_id`: FK
* `workflow_enrollment_id`: FK
* `contact_id`: FK
* `carrier_id`: FK
* `sent_at`: DateTime
* `status`: Enum (sent, delivered, read, failed)
* `provider_message_id`: String (The ID returned by WAHA/GSM)
* `cost`: Decimal (Optional)



---

### II. Rails Class Diagram (The Logic Layer)

This diagram outlines how the logic will be structured in your Rails `app/models`.

```ruby
# 1. The Tenant
class Brand < ApplicationRecord
  has_many :contacts
  has_many :carriers
  has_many :campaigns
end

# 2. The Channel Logic
class Carrier < ApplicationRecord
  belongs_to :brand
  # Uses Single Table Inheritance or just a 'channel' enum
  # Methods:
  # def send_message(to, body, media=nil) -> Abstract
end

class WhatsappCarrier < Carrier
  # Implements send_message using WAHA API
end

class SmsCarrier < Carrier
  # Implements send_message using GSM Gateway API
end

# 3. The Definition
class Campaign < ApplicationRecord
  belongs_to :brand
  belongs_to :trigger_list, class_name: 'ContactList'
  has_many :steps, class_name: 'CampaignStep', dependent: :destroy
  has_many :enrollments, class_name: 'WorkflowEnrollment'
end

class CampaignStep < ApplicationRecord
  belongs_to :campaign
  belongs_to :template
  belongs_to :carrier
  
  # Helper to calculate next run time
  def next_run_time(from_time)
    from_time + delay_value.send(delay_unit)
  end
end

# 4. The Engine (The most important class)
class WorkflowEnrollment < ApplicationRecord
  belongs_to :campaign
  belongs_to :contact
  belongs_to :current_step, class_name: 'CampaignStep', optional: true

  # State Machine Logic
  # 1. process_next_step!
  # 2. mark_as_failed!(reason)
  # 3. complete!
end

```

---

### III. System Architecture & Workers (Sidekiq)

Since we are using Rails, **Sidekiq** is the engine that drives this.

#### 1. The Trigger: Importing Contacts

* **Action:** User uploads CSV to a list.
* **Service:** `ContactImportService`
* Iterates through CSV rows.
* Finds or Initializes Contact by `phone_number`.
* Saves Contact.
* Creates `ListMembership`.
* **CRITICAL:** Triggers `CampaignEnrollmentJob`.



#### 2. The Enroller: `CampaignEnrollmentJob`

* **Triggered by:** `ContactImportService`
* **Logic:**
1. Checks if any **Active** Campaign is watching this List.
2. Checks if this Contact is *already* enrolled in that campaign.
3. If not, creates a `WorkflowEnrollment` (Status: Pending).
4. Schedules `WorkflowStepExecutorJob`.



#### 3. The Executor: `WorkflowStepExecutorJob`

* **Input:** `enrollment_id`
* **Logic:**
1. Loads the Enrollment.
2. Determines the **Next Step** (e.g., if current is Step 1, get Step 2).
3. **Sending Logic:**
* Calls `Carrier.send_message(...)`.
* **If Success:**
* Creates `InteractionLog` (Status: Sent).
* Updates Enrollment: `current_step = step_2`.
* Calculates Delay (e.g., 2 days).
* Schedules `WorkflowStepExecutorJob` for `Time.now + 2.days`.


* **If Fail:**
* Updates Enrollment Status to `Failed`.
* Triggers `AdminNotificationMailer`.







#### 4. The Reporter: Handling Statuses

* **WhatsApp (Real-time):**
* **Controller:** `Webhooks::WahaController`.
* Receives JSON from WAHA -> Finds `InteractionLog` by ID -> Updates status to `Read/Delivered`.


* **SMS (Polled):**
* **Worker:** `SmsDeliveryReportJob` (Runs every 10 mins).
* Queries GSM Gateway for messages sent in the last 10 mins.
* Bulk updates `InteractionLog`.



---

### IV. Development Roadmap for You

Since you are conceiving this project, here is the suggested build order:

1. **Phase 1: The Skeleton**
* Setup Rails + Postgres + Sidekiq + Redis.
* Build `Brand`, `Carrier`, `Template` CRUD.
* Implement the `ContactImportService` (CSV upload).


2. **Phase 2: The Sender**
* Build the `WhatsappService` (connect to WAHA).
* Build the `SmsService`.
* Test sending single messages manually.


3. **Phase 3: The Orchestrator**
* Build `Campaign` and `CampaignSteps`.
* Implement `WorkflowEnrollment` logic.
* Connect the "Import" action to the "Enrollment" trigger.


4. **Phase 4: The Loop**
* Implement the "Delay" logic (Sidekiq Scheduled Sets).
* Add the Reporting/Logging tables.


# Project Prompt: The Rails Follow-up Engine

**Role:** You are a Senior Ruby on Rails Architect and Backend Engineer. You are an expert in building high-volume, event-driven SaaS architectures using Rails, PostgreSQL, and Sidekiq.

**Project Overview:**
We are building a **Multi-Tenant Follow-up Engine**. This is an automation platform where multiple brands can manage contacts and launch linear outreach workflows (campaigns) via SMS and WhatsApp.

**Core Concept:**
Unlike a simple newsletter broadcaster, this is a **Drip Automation Engine**.

* **Trigger:** Workflows are triggered when a contact is added to a list (`ON_LIST_ENTRY`).
* **Timeline:** Timing is relative to the contact (e.g., "Step 2 sends 2 days after Step 1").
* **Infrastructure:** Heavy reliance on background processing (Sidekiq) for scheduling and execution.

### 1. Technical Stack

* **Framework:** Ruby on Rails 7+ (API Mode preferred or Monolith with ERB, specify if you have a preference).
* **Database:** PostgreSQL (Heavy use of UUIDs, JSONB, and Foreign Keys).
* **Background Jobs:** Sidekiq + Redis (Critical for managing delays and retries).
* **Architecture:** Service Object pattern for business logic; Skinny Controllers.

### 2. Data Model & Schema Strategy

The system must support multi-tenancy (Brands). All core entities belong to a `Brand`.

* **Organization:**
* `Brand`: UUID, name, timezone.
* `Carrier`: UUID, brand_id, channel (`sms`, `whatsapp`), config (`jsonb` - stores API keys/endpoints).


* **Audience:**
* `ContactList`: UUID, brand_id, name.
* `Contact`: UUID, brand_id, phone_number (Unique per brand), metadata.
* `ListMembership`: Join table between Contacts and Lists.


* **Assets:**
* `Template`: UUID, brand_id, content, media_url, channel_type.


* **Workflow Definition:**
* `Campaign`: UUID, brand_id, trigger_list_id, status (`draft`, `active`).
* `CampaignStep`: UUID, campaign_id, carrier_id, template_id, order (`integer`), delay_value, delay_unit (`minutes`, `hours`, `days`).


* **Workflow Execution (The Engine):**
* `WorkflowEnrollment`: UUID, campaign_id, contact_id, current_step_id, status (`pending`, `active`, `completed`, `failed`), next_execution_at.


* **Reporting:**
* `InteractionLog`: UUID, enrollment_id, status (`sent`, `delivered`, `failed`), provider_response (`jsonb`).



### 3. Key Business Logic & Rules

**A. Enrollment Logic (The Trigger)**

* When a CSV is uploaded or a contact is added to a `ContactList`:
* Check if there is an **Active Campaign** targeting this list.
* If yes, create a `WorkflowEnrollment` for the contact.
* **Idempotency:** If the contact is already enrolled and `active`, do NOT restart them. If they are `completed`, do not re-enroll (unless configured otherwise).

**B. Execution Logic (The Loop)**

* Workflows are strictly **linear** for now (Step 1 -> Delay -> Step 2).
* **Scheduling:** Use Sidekiq to schedule the next step based on the `delay_value` of the step definition.
* **Failure Handling:** If a step fails (API error from carrier), mark the Enrollment as `failed`, stop the workflow for that user, and trigger an Admin Notification. Do not proceed to the next step.
* **Updates:** If a Campaign Step is edited, users currently in the workflow should receive the *new* version when they reach that step.

**C. Carrier Abstraction (The Adapter)**

* We need a unified interface: `CarrierAdapter.new(carrier).send(to, body, media)`.
* **WhatsApp:** Connects to **WAHA API** (requires Base URL + Session Name). Supports PDF/Image attachments.
* **SMS:** Connects to **GSM Gateway APIs**. Strict length validation logic may be needed later, but handle basic sending now.

### 4. Implementation Priorities

Please help me implement this project step-by-step. I want to start with:

1. **The Schema:** Generate the Rails migration files for the core tables defined above.
2. **The Models:** Create the models with the correct associations and validations.
3. **The Services:**
* `ContactImportService`: Handles CSV parsing and finding/creating contacts.
* `CampaignEnrollmentService`: The logic that triggers when a contact enters a list.
* `WorkflowExecutorService`: The logic that runs a step and schedules the next one.
