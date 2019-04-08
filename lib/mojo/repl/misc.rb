# frozen_string_literal: true

require 'mojo/repl/misc/gem_list'
require 'mojo/repl/misc/pm'

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Misc
