# Login / Register appear two ways:
#   - as a popup over Home when someone clicks Login or Register in the top menu (frame requests), and
#   - as their own full pages for direct visits: any page that needs an account sends logged-out
#     visitors to /account/login (Devise), and links from emails open their page directly.
# Kept as a concern so the Devise controllers have one place for this behaviour.
module AuthPopup
  extend ActiveSupport::Concern
end
