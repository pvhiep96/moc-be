namespace :telegram do
  desc 'Gửi tin nhắn thử để kiểm tra cấu hình TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID'
  task test: :environment do
    abort 'Chưa cấu hình TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID' unless TelegramNotifier.configured?

    TelegramNotifier.send_message("✅ MOC backend (#{Rails.env}) đã kết nối Telegram thành công.")
    puts "Đã gửi tin thử tới chat: #{TelegramNotifier.chat_ids.join(', ')}"
  end

  desc 'Gửi lại thông báo Telegram cho liên hệ mới nhất (hoặc ID=...)'
  task resend_inquiry: :environment do
    inquiry = ENV['ID'] ? Inquiry.find(ENV['ID']) : Inquiry.order(:created_at).last
    abort 'Chưa có liên hệ nào' unless inquiry

    abort 'Chưa cấu hình TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID' unless TelegramNotifier.configured?

    TelegramNotifier.send_message(InquiryTelegramNotificationJob.message_for(inquiry))
    puts "Đã gửi thông báo cho inquiry ##{inquiry.id}"
  end
end
