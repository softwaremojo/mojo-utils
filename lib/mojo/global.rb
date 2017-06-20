# frozen_string_literal: true

require 'singleton'
require_relative 'string/match'

module Mojo
  class Global
    include Singleton

    attr_reader :global

    def initialize
      @global = {}
    end

    def method_missing(method_name, *args, &_)
      name = method_name.to_s

      return super unless respond_to_missing?(name)
      name.end_with?('=') ? @global[name.chomp('=').intern] = args[0] : @global[name.intern]
    end

    def respond_to_missing?(method_name, include_private = false)
      method_name.to_s.match?(/\A([a-zA-Z0-9_]+)(=)?\z/) || super
    end

    class << self
      def method_missing(method_name, *args, &block)
        if instance.respond_to?(method_name)
          instance.__send__(method_name, *args, &block)
        else
          super
        end
      end

      def respond_to_missing?(method_name, include_private = false)
        instance.respond_to?(method_name) || super
      end
    end
  end
end
