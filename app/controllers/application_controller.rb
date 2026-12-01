class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  def after_sign_in_path_for(_resource)
    root_path
  end
end
