# frozen_string_literal: true

require 'mojo/repl/shell/cat'
require 'mojo/repl/shell/chdir'
require 'mojo/repl/shell/clear'
require 'mojo/repl/shell/dir'
require 'mojo/repl/shell/pwd'

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Shell
