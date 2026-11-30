# Báo liên hệ mới (form Contact) về Telegram.
# Chạy nền để khách gửi form không phải chờ Telegram, và lỗi Telegram không làm hỏng việc lưu liên hệ.
class InquiryTelegramNotificationJob < ApplicationJob
  queue_as :default

  retry_on TelegramNotifier::Error, Net::OpenTimeout, Net::ReadTimeout, SocketError,
           Errno::ECONNREFUSED, Errno::ECONNRESET, OpenSSL::SSL::SSLError,
           wait: 30.seconds, attempts: 5

  discard_on ActiveJob::DeserializationError

  def perform(inquiry_id)
    inquiry = Inquiry.find_by(id: inquiry_id)
    return if inquiry.nil? # liên hệ đã bị xoá trước khi job chạy

    unless TelegramNotifier.configured?
      Rails.logger.warn("[Telegram] Bỏ qua thông báo inquiry ##{inquiry.id}: chưa cấu hình TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID")
      return
    end

    TelegramNotifier.send_message(self.class.message_for(inquiry))
  end

  def self.message_for(inquiry)
    h = ->(value) { ERB::Util.html_escape(value.to_s) }

    fields = {
      'Họ tên' => inquiry.full_name,
      'Email' => inquiry.email,
      'Khu vực' => inquiry.location,
      'Loại sự kiện' => inquiry.event_type,
      'Vai trò' => inquiry.role,
      'Ngày sự kiện' => inquiry.event_date&.strftime('%d/%m/%Y'),
      'Địa điểm sự kiện' => inquiry.event_location,
      'Ngân sách' => inquiry.budget,
      'Instagram' => inquiry.instagram,
      'Biết đến qua' => inquiry.source
    }

    lines = ['📩 <b>Liên hệ mới từ website</b>', '']
    fields.each do |label, value|
      lines << "<b>#{label}:</b> #{h.(value)}" if value.present?
    end
    lines << ''
    lines << '<b>Nội dung:</b>'
    lines << h.(inquiry.message.to_s.truncate(3000))
    lines << ''
    lines << "🕒 #{inquiry.created_at.in_time_zone('Asia/Ho_Chi_Minh').strftime('%H:%M %d/%m/%Y')}"
    lines << %(<a href="#{h.(admin_url(inquiry))}">Xem trong admin</a>)
    lines.join("\n")
  end

  def self.admin_url(inquiry)
    base = ENV.fetch('ADMIN_URL', 'https://admin.mocnguyenproductions.com').chomp('/')
    "#{base}/inquiries/#{inquiry.id}"
  end
end
