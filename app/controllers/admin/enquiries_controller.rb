module Admin
  class EnquiriesController < ApplicationController
    before_action :authenticate_admin

    def index
      @enquiries = Enquiry.newest_first
    end

    private

    # HTTP Basic auth is sufficient for a single-operator admin page over HTTPS.
    # Swap for Devise if you ever need multiple accounts or password resets.
    def authenticate_admin
      authenticate_or_request_with_http_basic("Admin") do |username, password|
        expected_user = ENV["ADMIN_USERNAME"]
        expected_pass = ENV["ADMIN_PASSWORD"]

        # Refuse access outright rather than granting it when unconfigured.
        next false if expected_user.blank? || expected_pass.blank?

        ActiveSupport::SecurityUtils.secure_compare(username, expected_user) &
          ActiveSupport::SecurityUtils.secure_compare(password, expected_pass)
      end
    end
  end
end
