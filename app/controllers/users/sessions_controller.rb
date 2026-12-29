class Users::SessionsController < Devise::SessionsController
  include AuthPopup
end
