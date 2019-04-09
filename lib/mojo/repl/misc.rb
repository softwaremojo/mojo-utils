# frozen_string_literal: true

require 'mojo/repl/misc/gem_list'
require 'mojo/repl/misc/pm'
require 'mojo/repl/misc/util'

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Misc
