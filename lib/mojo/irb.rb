require_relative 'irb/import'
require_relative 'irb/prompt'
require_relative 'irb/clipboard'
require_relative 'irb/benchmark'
require_relative 'irb/misc'
require_relative 'irb/rails'

require_relative 'object/interesting_methods'
require_relative 'object/local_methods'

include Mojo::IRB::Clipboard
include Mojo::IRB::Misc
include Mojo::IRB::Rails

Mojo::IRB::Prompt.apply!
