# main module definition
Dir["#{ File.dirname(__FILE__) }/mojo/*"].each do |lib|
  require lib.sub(/\.rb$/, '')
end

require_relative 'mojo/version'

require_relative 'mojo/object'
require_relative 'mojo/colour'
require_relative 'mojo/future'
require_relative 'mojo/hash'
require_relative 'mojo/kernel'
require_relative 'mojo/metameta'
require_relative 'mojo/multi_delegator'
require_relative 'mojo/string'
require_relative 'mojo/match'
