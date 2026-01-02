class Campaign < ApplicationRecord
  # Associations
  belongs_to :brand
  belongs_to :contact_list, foreign_key: :trigger_source_list_id
  has_many :campaign_steps, foreign_key: :campaign_id, class_name: 'CampaignStep', dependent: :destroy
  has_many :workflow_enrollments, foreign_key: :campaign_id, dependent: :destroy
  
  # Alias for compatibility
  alias_method :steps, :campaign_steps

  accepts_nested_attributes_for :campaign_steps, allow_destroy: true, reject_if: :all_blank

  # Enums
  enum status: { draft: 'draft', active: 'active', paused: 'paused', archived: 'archived' }

  # Validations
  validates :name, presence: true
  validates :status, presence: true, inclusion: { in: statuses.keys }

  # Callback to automatically assign step_orders if not provided
  before_validation :assign_step_orders
  
  # Callback to enroll existing contacts when campaign is activated
  after_update :enroll_existing_contacts, if: :saved_change_to_status_and_now_active?
  
  # Callback to enroll existing contacts when campaign is created as active
  after_create :enroll_existing_contacts, if: :active?

  private

  def saved_change_to_status_and_now_active?
    saved_change_to_status? && status == 'active'
  end

  def enroll_existing_contacts
    # Enroll all contacts that are currently in the trigger list
    # Stagger enrollments by 40 seconds each to avoid rate limits
    contact_list.contacts.each_with_index do |contact, index|
      delay_seconds = index * 40 # 40 seconds between each enrollment
      CampaignEnrollmentJob.set(wait: delay_seconds.seconds).perform_later(contact.id, contact_list.id)
    end
  end

  def assign_step_orders
    # Only resequence steps that are not marked for destruction
    active_steps = campaign_steps.reject(&:marked_for_destruction?)
    active_steps.each_with_index do |step, index|
      step.step_order = index + 1
    end
  end
end
