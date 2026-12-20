class StaticPagesController < ApplicationController
  # Polityka prywatności musi być dostępna także bez logowania.
  skip_before_action :authenticate_user!

  def privacy_policy
  end
end
