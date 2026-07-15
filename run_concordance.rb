require File.expand_path('../config/boot', __FILE__)
require File.expand_path('../config/application', __FILE__)
Rails.application.initialize!
Concord.new.run('author', 'name')
