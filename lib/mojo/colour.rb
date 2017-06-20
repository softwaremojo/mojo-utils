# frozen_string_literal: true

if RUBY_VERSION >= '2.3'
  require_relative 'colour/colour'
else
  require_relative 'colour/colour_pre23'
end
