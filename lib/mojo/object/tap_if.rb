# frozen_string_literal: true

module Mojo
  module Object
    module TapIf
      def tap_if(*args)
        if args.first.is_a? Proc
          yield self if self.instance_exec(&args.first)
        elsif (self && args.empty?) || args.first
          yield self
        end

        self
      end

      def tap_unless(*args)
        if args.first.is_a? Proc
          yield self unless self.instance_exec(&args.first)
        elsif (!self && args.empty?) || (!args.empty? && !args.first)
          yield self
        end

        self
      end
    end
  end
end

Object.include Mojo::Object::TapIf
