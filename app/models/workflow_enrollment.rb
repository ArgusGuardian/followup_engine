class WorkflowEnrollment < ApplicationRecord
  # Associations
  belongs_to :campaign
  belongs_to :contact
  belongs_to :current_step, class_name: 'CampaignStep', optional: true
  has_many :interaction_logs, dependent: :destroy

  # Enums
  enum status: { pending: 'pending', active: 'active', completed: 'completed', failed: 'failed', cancelled: 'cancelled' }

  # Validations
  validates :contact_id, uniqueness: { scope: :campaign_id }
  validates :status, presence: true, inclusion: { in: statuses.keys }

  # Scopes
  scope :ready_for_execution, -> { where('next_execution_at <= ?', Time.current).where(status: ['pending', 'active']) }

  # Instance methods
  def process_next_step!
    # Determine the next step
    next_step = if current_step.nil?
      campaign.steps.order(:step_order).first
    else
      campaign.steps.where('step_order > ?', current_step.step_order).order(:step_order).first
    end

    # If no more steps, mark as completed
    if next_step.nil?
      complete!
      return
    end

    # Execute the step
    begin
      # Send the message via carrier
      carrier = next_step.carrier
      template = next_step.template
      
      # Create interaction log
      log = interaction_logs.create!(
        brand_id: campaign.brand_id,
        contact_id: contact.id,
        carrier_id: carrier.id,
        status: 'pending',
        sent_at: Time.current
      )

      # Send message using carrier adapter
      result = CarrierAdapter.new(carrier).send(
        to: contact.phone_number,
        body: template.content,
        media: template.media_url
      )

      # Update log with result
      log.update!(
        status: 'sent',
        provider_message_id: result[:message_id],
        provider_response: result
      )

      # Determine next execution time
      # For the first step transitioning to second step, use the delay from step 2
      # The delay represents "wait X time before sending this step"
      next_next_step = campaign.steps.where('step_order > ?', next_step.step_order).order(:step_order).first
      
      if next_next_step
        # Schedule based on the delay of the NEXT step
        # Add 40 seconds minimum to avoid rate limiting
        step_delay = next_next_step.next_run_time(Time.current)
        next_exec_time = [step_delay, Time.current + 40.seconds].max
      else
        # No more steps after this one
        next_exec_time = nil
      end

      # Update enrollment
      update!(
        current_step: next_step,
        status: 'active',
        next_execution_at: next_exec_time
      )

      # Schedule next execution if there are more steps
      if next_exec_time
        WorkflowStepExecutorJob.set(wait_until: next_exec_time).perform_later(id)
      else
        # Mark as completed if no more steps
        complete!
      end

    rescue StandardError => e
      mark_as_failed!(e.message)
    end
  end

  def mark_as_failed!(reason)
    update!(
      status: 'failed',
      failure_reason: reason,
      next_execution_at: nil
    )
    # TODO: Trigger admin notification
  end

  def complete!
    update!(
      status: 'completed',
      next_execution_at: nil
    )
  end

  def current_step_index
    return -1 if current_step.nil?
    current_step.step_order - 1
  end

  def next_run_time
    next_execution_at
  end
end
