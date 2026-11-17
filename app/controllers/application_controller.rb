class ApplicationController < ActionController::Base
  def index
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  end
  def after_sign_in_path_for(resource)
  "/home"
  end
end
