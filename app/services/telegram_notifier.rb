require 'net/http'
require 'json'

# Gửi tin nhắn qua Telegram Bot API.
#
# Cấu hình bằng biến môi trường:
#   TELEGRAM_BOT_TOKEN  - token của bot (lấy từ @BotFather)
#   TELEGRAM_CHAT_ID    - chat nhận tin; nhiều chat thì phân cách bằng dấu phẩy
#                         (group/channel thường là số âm, ví dụ -1001234567890)
class TelegramNotifier
  class Error < StandardError; end

  API_BASE = 'https://api.telegram.org'.freeze
  MAX_LENGTH = 4096 # giới hạn độ dài 1 tin nhắn của Telegram

  def self.configured?
    ENV['TELEGRAM_BOT_TOKEN'].present? && chat_ids.any?
  end

  def self.chat_ids
    ENV.fetch('TELEGRAM_CHAT_ID', '').split(',').map(&:strip).reject(&:blank?)
  end

  # text dùng parse_mode HTML: tự escape dữ liệu người dùng trước khi truyền vào.
  def self.send_message(text)
    raise Error, 'TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID chưa được cấu hình' unless configured?

    chat_ids.each { |chat_id| post_message(chat_id, text) }
  end

  def self.post_message(chat_id, text)
    uri = URI("#{API_BASE}/bot#{ENV.fetch('TELEGRAM_BOT_TOKEN')}/sendMessage")
    payload = {
      chat_id: chat_id,
      text: text.to_s.truncate(MAX_LENGTH),
      parse_mode: 'HTML',
      disable_web_page_preview: true
    }

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      http.post(uri.path, payload.to_json, 'Content-Type' => 'application/json')
    end

    body = JSON.parse(response.body) rescue {}
    return true if response.is_a?(Net::HTTPSuccess) && body['ok']

    # Không đưa URL (chứa token) vào thông báo lỗi.
    message = "Telegram API lỗi (chat #{chat_id}): HTTP #{response.code} #{body['description']}"
    # Group thường được nâng cấp lên supergroup thì đổi chat ID (dạng -100...): ghi ID mới vào log.
    new_id = body.dig('parameters', 'migrate_to_chat_id')
    message += " -> đổi TELEGRAM_CHAT_ID thành #{new_id}" if new_id
    raise Error, message
  end
  private_class_method :post_message
end
