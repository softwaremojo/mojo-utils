# frozen_string_literal: true

require 'mojo'
require 'minitest/autorun'
require 'minitest/reporters'

Minitest::Reporters.use! Minitest::Reporters::ProgressReporter.new

Dir[File.expand_path('support/**/*.rb', __dir__)].sort.each(&method(:require))

module Minitest
  class Test
    def foobar
      @foobar ||= Minitest::Mock.new
    end
  end
end
