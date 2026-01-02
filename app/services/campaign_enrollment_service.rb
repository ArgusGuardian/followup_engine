class CampaignEnrollmentService
  attr_reader :contact, :contact_list

  def initialize(contact:, contact_list:)
    @contact = contact
    @contact_list = contact_list
  end

  def call
    # Find all active campaigns watching this list
    active_campaigns = Campaign.active.where(trigger_source_list_id: contact_list.id)

    active_campaigns.each do |campaign|
      enroll_in_campaign(campaign)
    end
  end

  private

  def enroll_in_campaign(campaign)
    # Check if already enrolled
    existing_enrollment = WorkflowEnrollment.find_by(
      campaign: campaign,
      contact: contact
    )

    # Idempotency check
    if existing_enrollment
      # If already active, don't restart
      return if existing_enrollment.active?
      
      # If completed, don't re-enroll (unless campaign is configured to allow it)
      return if existing_enrollment.completed?
      
      # If failed or cancelled, we could optionally re-enroll
      # For now, skip re-enrollment
      return
    end

    # Calculate staggered execution time to avoid rate limits
    # Count existing enrollments for this campaign to determine position in queue
    enrollment_count = WorkflowEnrollment.where(campaign: campaign).count
    delay_seconds = enrollment_count * 40 # 40 seconds between each message
    execution_time = Time.current + delay_seconds.seconds

    # Create new enrollment
    enrollment = WorkflowEnrollment.create!(
      campaign: campaign,
      contact: contact,
      status: 'pending',
      current_step: nil,
      next_execution_at: execution_time
    )

    # Schedule the first step execution with delay
    WorkflowStepExecutorJob.set(wait_until: execution_time).perform_later(enrollment.id)
  end
end
