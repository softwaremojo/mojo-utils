# frozen_string_literal: true

require 'amazing_print'
require 'hirb-unicode'

require 'mojo'
require 'mojo/console/benchmark'
require 'mojo/console/grab'
require 'mojo/console/prompt'
require 'mojo/console/rails'
require 'mojo/console/shell'

Hirb.enable
Hirb::View.toggle_pager

chuck('hirb/console').on_top
chuck('factory_bot/syntax/methods').on_top
