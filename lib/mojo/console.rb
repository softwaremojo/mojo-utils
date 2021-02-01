# frozen_string_literal: true

require 'amazing_print'
require 'hirb-unicode'

require 'mojo'
require 'mojo/console/benchmark'
require 'mojo/console/grab'
require 'mojo/console/hirb'
require 'mojo/console/prompt'
require 'mojo/console/rails'
require 'mojo/console/shell'

chuck('Hirb::Console').on_top
chuck('FactoryBot::Syntax::Methods').on_top
