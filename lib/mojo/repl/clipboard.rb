# frozen_string_literal: true

require 'mojo/repl/clipboard/copy'
require 'mojo/repl/clipboard/paste'
require 'mojo/repl/clipboard/ep'

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Clipboard
