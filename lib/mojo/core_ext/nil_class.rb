# frozen_string_literal: true

module Mojo
  module CoreExt
    # Makes +nil.try+ call methods that nil actually has. Active Support's
    # version always returns nil, so a predicate condition on nil, such as
    # +nil.tap_unless(:nil?)+, would always read as false. With only a block,
    # it still returns nil.
    module NilClass
      def try(*args, &)
        return if args.empty?

        public_send(*args, &) if respond_to? args.first
      end
    end
  end
end

NilClass.prepend Mojo::CoreExt::NilClass
