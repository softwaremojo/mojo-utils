Dir['mojo/*'].each do |lib|
  require File.dirname(__FILE__) + "/#{ lib.sub(/\.rb$/, '') }"
end
