# frozen_string_literal: true

require 'mojo/irb/shell/cat'
require 'mojo/irb/shell/chdir'
require 'mojo/irb/shell/clear'
require 'mojo/irb/shell/dir'
require 'mojo/irb/shell/pwd'

TOPLEVEL_BINDING.eval('self').extend Mojo::IRB::Shell
