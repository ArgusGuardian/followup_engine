class WorkflowExecutorService
  attr_reader :enrollment

  def initialize(enrollment)
    @enrollment = enrollment
  end

  def call
    # Check if enrollment is ready to execute
    return unless enrollment.pending? || enrollment.active?
    return if enrollment.next_execution_at && enrollment.next_execution_at > Time.current

    # Process the next step
    enrollment.process_next_step!
  end
end
