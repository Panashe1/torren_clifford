class ContactMailer < ApplicationMailer
  # Notifies the studio that someone submitted the contact form.
  # reply_to is the visitor's address so hitting "Reply" just works, while the
  # envelope sender stays on our own verified domain.
  def new_enquiry(enquiry)
    @enquiry = enquiry

    mail(
      to:       ENV.fetch("MAIL_TO", "contact@example.com"),
      reply_to: %("#{enquiry.name}" <#{enquiry.email}>),
      subject:  "New enquiry — #{enquiry.display_subject}"
    )
  end
end
