class Inquiry < ApplicationRecord
  validates :full_name, :email, :message, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  after_create_commit :notify_telegram

  private

  def notify_telegram
    InquiryTelegramNotificationJob.perform_later(id)
  end
end

# == Schema Information
#
# Table name: inquiries
#
#  id             :bigint           not null, primary key
#  full_name      :string
#  email          :string
#  location       :string
#  event_type     :string
#  role           :string
#  event_date     :date
#  event_location :string
#  budget         :string
#  instagram      :string
#  source         :string
#  message        :text
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
