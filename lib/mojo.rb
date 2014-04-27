# main module definition
Dir["#{ File.dirname(__FILE__) }/mojo/*"].each do |lib|
  require lib.sub(/\.rb$/, '')
end
