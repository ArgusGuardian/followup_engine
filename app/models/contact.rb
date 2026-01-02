class Contact < ApplicationRecord
  # Associations
  belongs_to :brand
  has_many :list_memberships, dependent: :destroy
  has_many :contact_lists, through: :list_memberships
  has_many :workflow_enrollments, dependent: :destroy
  has_many :interaction_logs, dependent: :destroy

  # Validations
  validates :phone_number, presence: true, uniqueness: { scope: :brand_id }
  validates :phone_number, format: { with: /\A\+?[1-9]\d{1,14}\z/, message: "must be a valid phone number" }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  # Normalize phone number before validation
  before_validation :normalize_phone_number

  # Instance methods
  def name
    [first_name, last_name].compact.join(' ').presence || phone_number
  end

  private

  def normalize_phone_number
    return unless phone_number.present?
    # Remove all non-digit characters except leading +
    self.phone_number = phone_number.gsub(/[^\d+]/, '')
  end
end
