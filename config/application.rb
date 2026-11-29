require_relative 'boot'

require 'rails/all'

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Moc2025Be
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
    
    # Ensure services directory is autoloaded
    config.autoload_paths += %W(#{config.root}/app/services)
    config.eager_load_paths += %W(#{config.root}/app/services)

    # Nén gzip response JSON của API (nginx mặc định chỉ gzip text/html).
    # Không nén video/ảnh (đã nén sẵn, nén lại chỉ tốn CPU).
    # Địa chỉ website công khai (moc-fe): link "Xem trên website" và khung xem trước của trang
    # "Sửa giao diện website". Đặt FRONTEND_URL để ghi đè.
    config.x.frontend_url = ENV.fetch('FRONTEND_URL') do
      Rails.env.production? ? 'https://www.mocproductions.com' : 'http://localhost:3000'
    end

    config.middleware.use Rack::Deflater,
                          if: lambda { |_env, _status, headers, _body|
                            headers['Content-Type'].to_s.include?('json')
                          }
  end
end
