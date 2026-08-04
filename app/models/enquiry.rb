class Enquiry < ApplicationRecord
  validates :name,    presence: true, length: { maximum: 100 }
  validates :email,   presence: true, length: { maximum: 255 },
                      format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :subject, length: { maximum: 150 }
  validates :message, presence: true, length: { maximum: 5_000 }

  scope :newest_first, -> { order(created_at: :desc) }

  # Subject line shown in the notification email and the admin list.
  def display_subject
    subject.presence || "General enquiry"
  end
end
