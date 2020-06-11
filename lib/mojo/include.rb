# frozen_string_literal: true

require 'active_support/inflector'

module Mojo
  class << self
    def maybe_include(mod)
      name = mod.name
      parts = name.split('::')
      constant = parts[1..-2].join('::').constantize
      return if mod.instance_methods.any? { |method| constant.methods.include? method }

      constant.include mod
    end

    def top_extend(mod)
      mod = mod.to_s.camelize.constantize unless mod.is_a? Module
      TOPLEVEL_BINDING.eval('self').extend mod
    end
  end
end
