class EnquiriesController < ApplicationController
  def create
    # Honeypot: a field hidden from humans via CSS. Bots fill every input they
    # find, so anything non-blank here is spam. Feign success rather than
    # erroring, so the bot has no signal to adapt to.
    if params[:company].present?
      return redirect_to contact_path, notice: t_sent
    end

    @enquiry = Enquiry.new(enquiry_params.merge(ip_address: request.remote_ip))

    if @enquiry.save
      deliver_notification(@enquiry)
      redirect_to contact_path, notice: t_sent
    else
      flash.now[:alert] = @enquiry.errors.full_messages.to_sentence
      render "pages/contact", status: :unprocessable_entity
    end
  end

  private

  def enquiry_params
    params.require(:enquiry).permit(:name, :email, :subject, :message)
  end

  # The enquiry is already persisted by this point, so a provider outage must
  # not read as a lost message to the visitor — log it and follow up from the
  # stored record instead.
  def deliver_notification(enquiry)
    ContactMailer.new_enquiry(enquiry).deliver_now
  rescue StandardError => e
    Rails.logger.error("Contact mail delivery failed for Enquiry##{enquiry.id}: #{e.class}: #{e.message}")
  end

  def t_sent
    "Thanks — your message has been sent. I'll be in touch shortly."
  end
end
