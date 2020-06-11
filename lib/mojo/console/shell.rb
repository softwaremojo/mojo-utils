# frozen_string_literal: true

require 'mojo/console/shell/cat'
require 'mojo/console/shell/chdir'
require 'mojo/console/shell/clear'
require 'mojo/console/shell/dir'
require 'mojo/console/shell/pwd'

<<<<<<< HEAD
TOPLEVEL_BINDING.eval('self').extend Mojo::Console::Shell
=======
Mojo.top_extend 'mojo/console/shell'
>>>>>>> 90bb874... chore: got rid of a lot of crap
