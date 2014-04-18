%w(colour hash metameta).each do |lib|
  require File.dirname(__FILE__) + "/mojo/#{ lib }"
end
