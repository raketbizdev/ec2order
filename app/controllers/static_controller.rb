class StaticController < ApplicationController
  # Landing page is public, no auth
  skip_before_action :authenticate_user!, only: [ :landing ], raise: false

  def landing
  end

  def dashboard
    # Dashboard requires authentication
    authenticate_user!
  end
end
