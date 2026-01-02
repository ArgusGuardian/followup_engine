class WorkflowStepExecutorJob < ApplicationJob
  queue_as :default

  def perform(enrollment_id)
    enrollment = WorkflowEnrollment.find(enrollment_id)
    
    WorkflowExecutorService.new(enrollment).call
  end
end
