# Follow Engine API Documentation

## Base URL
```
http://localhost:3000/api/v1
```

## Response Format

All API responses follow a consistent structure:

### Success Response
```json
{
  "success": true,
  "data": { ... }
}
```

### Error Response
```json
{
  "success": false,
  "error": "Error message",
  "errors": ["Detailed error 1", "Detailed error 2"]
}
```

## Authentication
> 🔒 **Note**: Authentication is not yet implemented. All endpoints currently use the first Brand in the database.
> TODO: Implement JWT or API key authentication

---

## Endpoints

### 1. Brands

#### Get Brand Details
```http
GET /api/v1/brands/:id
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "bd3fd937-d5cd-400b-b016-13d557fa2c79",
    "name": "Demo Brand",
    "timezone": "UTC",
    "created_at": "2026-01-02T01:01:04.380Z",
    "stats": {
      "contacts": 4,
      "campaigns": 1,
      "carriers": 2,
      "templates": 3,
      "contact_lists": 1
    }
  }
}
```

---

### 2. Contact Lists

#### List All Contact Lists
```http
GET /api/v1/contact_lists
```

**Response Example:**
```json
{
  "success": true,
  "data": [
    {
      "id": "c6ecb035-9e4c-45db-bd45-e7e0da18bf51",
      "name": "New Subscribers",
      "contact_count": 3,
      "created_at": "2026-01-02T01:01:04.512Z",
      "updated_at": "2026-01-02T01:01:04.512Z"
    }
  ]
}
```

#### Create Contact List
```http
POST /api/v1/contact_lists
```

**Request Body:**
```json
{
  "contact_list": {
    "name": "VIP Customers"
  }
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "new-uuid",
    "name": "VIP Customers",
    "contact_count": 0,
    "created_at": "2026-01-02T...",
    "updated_at": "2026-01-02T..."
  }
}
```

#### Get Contact List Details
```http
GET /api/v1/contact_lists/:id
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "c6ecb035-9e4c-45db-bd45-e7e0da18bf51",
    "name": "New Subscribers",
    "contact_count": 3,
    "created_at": "2026-01-02T01:01:04.512Z",
    "updated_at": "2026-01-02T01:01:04.512Z",
    "contacts": [
      {
        "id": "contact-uuid",
        "phone_number": "+15551234567",
        "first_name": "Alice",
        "last_name": "Johnson",
        "email": "alice@example.com"
      }
    ]
  }
}
```

---

### 3. Contacts

#### Create Single Contact
```http
POST /api/v1/contacts
```

**Request Body:**
```json
{
  "contact": {
    "phone_number": "+15551234567",
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com"
  },
  "list_id": "optional-list-uuid"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "c8df14d1-0523-4a7d-b918-71dc883fe5de",
    "phone_number": "+15551234567",
    "first_name": "John",
    "last_name": "Doe",
    "email": "john@example.com",
    "created_at": "2026-01-02T..."
  }
}
```

**Notes:**
- If `list_id` is provided, the contact will be automatically added to that list
- Adding to a list triggers campaign enrollment if any active campaigns are watching that list

#### Import Contacts from CSV
```http
POST /api/v1/contacts/import
```

**Request (multipart/form-data):**
- `file`: CSV file upload
- `list_id`: UUID of the target contact list (required)

**CSV Format:**
```csv
phone_number,first_name,last_name,email
+15551234567,John,Doe,john@example.com
+15559876543,Jane,Smith,jane@example.com
```

**Response:**
```json
{
  "success": true,
  "data": {
    "message": "Contacts imported successfully",
    "imported": 2,
    "updated": 0,
    "failed": 0,
    "errors": []
  }
}
```

**cURL Example:**
```bash
curl -X POST http://localhost:3000/api/v1/contacts/import \
  -F "file=@contacts.csv" \
  -F "list_id=c6ecb035-9e4c-45db-bd45-e7e0da18bf51"
```

**Notes:**
- Import automatically triggers campaign enrollment for active campaigns
- Background jobs process enrollments asynchronously via Sidekiq

---

### 4. Campaigns

#### List All Campaigns
```http
GET /api/v1/campaigns
```

**Response Example:**
```json
{
  "success": true,
  "data": [
    {
      "id": "4d21fb2c-9fa1-4c09-9ea5-8d5466eaf618",
      "name": "Onboarding Flow",
      "status": "active",
      "trigger_list": {
        "id": "c6ecb035-9e4c-45db-bd45-e7e0da18bf51",
        "name": "New Subscribers"
      },
      "step_count": 3,
      "enrollment_count": 3,
      "created_at": "2026-01-02T...",
      "updated_at": "2026-01-02T..."
    }
  ]
}
```

#### Create Campaign
```http
POST /api/v1/campaigns
```

**Request Body:**
```json
{
  "campaign": {
    "name": "Welcome Series",
    "trigger_source_list_id": "list-uuid",
    "status": "draft"
  },
  "steps": [
    {
      "template_id": "template-uuid",
      "carrier_id": "carrier-uuid",
      "step_order": 1,
      "delay_value": 0,
      "delay_unit": "minutes"
    },
    {
      "template_id": "template-uuid-2",
      "carrier_id": "carrier-uuid",
      "step_order": 2,
      "delay_value": 2,
      "delay_unit": "days"
    }
  ]
}
```

**Response:**
Returns full campaign details including all steps (see Show Campaign response)

#### Get Campaign Details
```http
GET /api/v1/campaigns/:id
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "id": "4d21fb2c-9fa1-4c09-9ea5-8d5466eaf618",
    "name": "Onboarding Flow",
    "status": "active",
    "trigger_list": {
      "id": "c6ecb035-9e4c-45db-bd45-e7e0da18bf51",
      "name": "New Subscribers"
    },
    "steps": [
      {
        "id": "step-uuid",
        "step_order": 1,
        "delay_value": 0,
        "delay_unit": "minutes",
        "template": {
          "id": "template-uuid",
          "name": "Welcome Message",
          "content": "Welcome! 👋",
          "message_type": "whatsapp"
        },
        "carrier": {
          "id": "carrier-uuid",
          "name": "Demo WhatsApp",
          "channel": "whatsapp"
        }
      }
    ],
    "enrollment_stats": {
      "total": 3,
      "pending": 0,
      "active": 3,
      "completed": 0,
      "failed": 0
    },
    "created_at": "2026-01-02T...",
    "updated_at": "2026-01-02T..."
  }
}
```

#### Update Campaign Status
```http
PATCH /api/v1/campaigns/:id
```

**Request Body (Status Update):**
```json
{
  "status": "active"
}
```

**Valid Status Values:**
- `draft` - Campaign not yet running
- `active` - Campaign enrolling new contacts
- `paused` - Campaign temporarily stopped
- `archived` - Campaign ended

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "4d21fb2c-9fa1-4c09-9ea5-8d5466eaf618",
    "name": "Onboarding Flow",
    "status": "active",
    "message": "Campaign status updated to active"
  }
}
```

**Request Body (Other Updates):**
```json
{
  "campaign": {
    "name": "New Campaign Name",
    "trigger_source_list_id": "new-list-uuid"
  }
}
```

---

## Workflow Example

### Complete Campaign Setup via API

```bash
# 1. Create a contact list
LIST_RESPONSE=$(curl -X POST http://localhost:3000/api/v1/contact_lists \
  -H "Content-Type: application/json" \
  -d '{"contact_list": {"name": "New Customers"}}')
LIST_ID=$(echo $LIST_RESPONSE | jq -r '.data.id')

# 2. Import contacts
curl -X POST http://localhost:3000/api/v1/contacts/import \
  -F "file=@contacts.csv" \
  -F "list_id=$LIST_ID"

# 3. Create a campaign (assumes templates and carriers exist)
CAMPAIGN_RESPONSE=$(curl -X POST http://localhost:3000/api/v1/campaigns \
  -H "Content-Type: application/json" \
  -d '{
    "campaign": {
      "name": "Welcome Flow",
      "trigger_source_list_id": "'$LIST_ID'",
      "status": "draft"
    },
    "steps": [
      {
        "template_id": "template-uuid",
        "carrier_id": "carrier-uuid",
        "step_order": 1,
        "delay_value": 0,
        "delay_unit": "minutes"
      }
    ]
  }')
CAMPAIGN_ID=$(echo $CAMPAIGN_RESPONSE | jq -r '.data.id')

# 4. Activate the campaign
curl -X PATCH http://localhost:3000/api/v1/campaigns/$CAMPAIGN_ID \
  -H "Content-Type: application/json" \
  -d '{"status": "active"}'

# 5. View campaign details
curl http://localhost:3000/api/v1/campaigns/$CAMPAIGN_ID | jq .
```

---

## Error Handling

### Common HTTP Status Codes

- `200 OK` - Request successful
- `201 Created` - Resource created successfully
- `400 Bad Request` - Invalid request parameters
- `404 Not Found` - Resource not found
- `422 Unprocessable Entity` - Validation failed
- `500 Internal Server Error` - Server error

### Error Response Example

```json
{
  "success": false,
  "error": "Validation failed",
  "errors": [
    "Phone number can't be blank",
    "Phone number must be a valid phone number"
  ]
}
```

---

## Background Processing

The API integrates with Sidekiq for background job processing:

### Automatic Jobs
1. **Contact Import** → Triggers `CampaignEnrollmentJob` for each contact
2. **Campaign Enrollment** → Creates workflow enrollments
3. **Workflow Execution** → Schedules message sending with delays

### Monitoring Jobs
- Sidekiq Web UI: http://localhost:3000/sidekiq
- View queues, processed jobs, failures, and retries

---

## Testing with cURL

### Get Brand Info
```bash
curl http://localhost:3000/api/v1/brands/BRAND_ID | jq .
```

### List Contact Lists
```bash
curl http://localhost:3000/api/v1/contact_lists | jq .
```

### Create Contact
```bash
curl -X POST http://localhost:3000/api/v1/contacts \
  -H "Content-Type: application/json" \
  -d '{
    "contact": {
      "phone_number": "+15551234567",
      "first_name": "John",
      "last_name": "Doe",
      "email": "john@example.com"
    }
  }' | jq .
```

### Import CSV
```bash
curl -X POST http://localhost:3000/api/v1/contacts/import \
  -F "file=@contacts.csv" \
  -F "list_id=LIST_UUID" | jq .
```

### Update Campaign Status
```bash
curl -X PATCH http://localhost:3000/api/v1/campaigns/CAMPAIGN_ID \
  -H "Content-Type: application/json" \
  -d '{"status": "active"}' | jq .
```

---

## Rate Limiting
> ⚠️ **Not yet implemented**
> TODO: Implement rate limiting using Rack::Attack or similar

## Pagination
> ⚠️ **Not yet implemented**
> TODO: Add pagination to list endpoints (contact_lists, campaigns)

## Webhooks
> ⚠️ **Planned feature**
> Future endpoints for receiving delivery status updates from carriers

---

## Additional Resources

- **Health Check**: `GET /up`
- **Sidekiq Dashboard**: `/sidekiq` (web interface)
- **Root Endpoint**: `GET /` (API info)

For detailed business logic documentation, see [PROJECT_README.md](../PROJECT_README.md)
