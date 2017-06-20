# frozen_string_literal: true

require_relative 'irb/import'
require_relative 'irb/fast_load'
require_relative 'pry/prompt'
require_relative 'irb/clipboard'
require_relative 'irb/benchmark'
require_relative 'irb/misc'
require_relative 'irb/rails'
require_relative 'irb/shell'

require_relative 'dev'

require_relative 'object/interesting_methods'
require_relative 'object/local_methods'

require_relative 'match'

Mojo::Pry::Prompt.apply!
