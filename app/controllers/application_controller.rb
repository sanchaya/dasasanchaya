class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception
  before_action :set_local_language
  include SeoHelper

  def set_local_language
    I18n.locale = 'kn'
  end

end
