%w(colour hash metameta version).each do |lib|
  require File.dirname(__FILE__) + "/mojo/#{ lib }"
end
