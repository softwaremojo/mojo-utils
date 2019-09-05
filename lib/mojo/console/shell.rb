# frozen_string_literal: true

require 'mojo/console/shell/cat'
require 'mojo/console/shell/chdir'
require 'mojo/console/shell/clear'
require 'mojo/console/shell/dir'
require 'mojo/console/shell/pwd'

TOPLEVEL_BINDING.eval('self').extend Mojo::Console::Shell
