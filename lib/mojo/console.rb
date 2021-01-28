# frozen_string_literal: true

require 'amazing_print'
require 'hirb-unicode'

require 'mojo'
require 'mojo/console/benchmark'
require 'mojo/console/grab'
require 'mojo/console/prompt'
require 'mojo/console/rails'
require 'mojo/console/shell'

{
  Hirb => %i[config],
  Hirb::View => %i[config enabled output_method]
}.each do |klass, ivars|
  ivars.each { |ivar| klass.instance_variable_set "@#{ivar}", nil }
end

Hirb.enable
Hirb::View.toggle_pager

chuck('Hirb::Console').on_top
chuck('FactoryBot::Syntax::Methods').on_top
