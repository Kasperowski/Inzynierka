require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Make code changes take effect immediately without server restart.
  config.enable_reloading = true

  # Do not eager load code on boot.
  config.eager_load = false

  # Show full error reports.
  config.consider_all_requests_local = true

  # Enable server timing.
  config.server_timing = true

  # Enable/disable Action Controller caching.
  if Rails.root.join("tmp/caching-dev.txt").exist?
    config.action_controller.perform_caching = true
    config.action_controller.enable_fragment_cache_logging = true
    config.public_file_server.headers = { "cache-control" => "public, max-age=#{2.days.to_i}" }
  else
    config.action_controller.perform_caching = false
  end

  config.cache_store = :memory_store

  # Zezwól na ruch z domeny Ngrok
  config.hosts << ".ngrok-free.app"
  config.hosts << /.*\.ngrok-free\.dev/

  # Store uploaded files on the local file system.
  config.active_storage.service = :local

  # --- KONFIGURACJA MAILER (MAILTRAP) ---

  # Zmieniamy na true, aby widzieć błędy połączenia SMTP w konsoli
  config.action_mailer.raise_delivery_errors = true
  config.action_mailer.perform_caching = false

  # Ustawienie Mailtrap jako metody dostarczania maili
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    user_name: 'c20e6da8437b3a',
    password: 'cbf6c416ebff61',
    address: 'sandbox.smtp.mailtrap.io',
    host: 'sandbox.smtp.mailtrap.io',
    port: '2525',
    authentication: :login
  }

  # Ustawienie domyślnego hosta dla linków w mailach
  config.action_mailer.default_url_options = { host: 'localhost', port: 80 }

  # ---------------------------------------

  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.active_record.query_log_tags_enabled = true
  config.active_job.verbose_enqueue_logs = true
  config.action_dispatch.verbose_redirect_logs = true
  config.assets.quiet = true
  config.action_view.annotate_rendered_view_with_filenames = true
  config.action_controller.raise_on_missing_callback_actions = true

end