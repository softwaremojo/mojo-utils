# frozen_string_literal: true

require 'mojo/console/clipboard/copy'
require 'mojo/console/clipboard/paste'
require 'mojo/console/clipboard/ep'

TOPLEVEL_BINDING.eval('self').extend Mojo::Console::Clipboard
