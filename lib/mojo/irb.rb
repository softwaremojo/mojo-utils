# frozen_string_literal: true

require 'rainbow/refinement'

require 'mojo/repl/benchmark'
require 'mojo/repl/clipboard'
require 'mojo/repl/fast_load'
require 'mojo/repl/import'
require 'mojo/repl/irb/remind'
require 'mojo/repl/misc'
require 'mojo/repl/prompt/irb'
require 'mojo/repl/rails'
require 'mojo/repl/shell'

require 'mojo/dev'

require 'mojo/object/interesting_methods'
require 'mojo/object/local_methods'

Mojo::REPL::Prompt.apply!
