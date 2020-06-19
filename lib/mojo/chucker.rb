# frozen_string_literal: true

require 'active_support/inflector'

module Mojo
  class Chucker
    attr_reader :mod

    class << self
      alias chuck new
    end

    def initialize(mod)
      @mod = to_constant(mod)
    end

    def on(cheese)
      cheese = to_constant(cheese)
      cheese.extend mod if cheese && mod
    end

    def on_top
      on TOPLEVEL_BINDING.eval('self')
    end

    private

    def to_constant(name)
      name.class.in?([String, Symbol]) ? name.to_s.camelize.safe_constantize : name
    end
  end
end
