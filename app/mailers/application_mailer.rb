class ApplicationMailer < ActionMailer::Base
  # Must be an address on a domain you have verified with your mail provider —
  # sending as the visitor's own address would fail SPF/DKIM and land in spam.
  default from: ENV.fetch("MAIL_FROM", "contact@example.com")
  layout "mailer"
end

