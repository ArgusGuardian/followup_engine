class CampaignStep < ApplicationRecord
  # Associations
  belongs_to :campaign, optional: true
  belongs_to :template
  belongs_to :carrier
  has_many :workflow_enrollments, foreign_key: :current_step_id, dependent: :nullify

  # Enums
  enum delay_unit: { minutes: 'minutes', hours: 'hours', days: 'days' }

  # Validations
  validates :step_order, presence: true
  validates :step_order, numericality: { only_integer: true, greater_than: 0 }
  validates :step_order, uniqueness: { scope: :campaign_id }, if: -> { campaign&.persisted? }
  validates :delay_value, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :delay_unit, presence: true, inclusion: { in: delay_units.keys }

  # Instance methods
  def next_run_time(from_time = Time.current)
    from_time + delay_value.send(delay_unit)
  end
end
