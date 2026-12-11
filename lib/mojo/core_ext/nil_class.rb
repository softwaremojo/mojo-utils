# frozen_string_literal: true

module Mojo
  module CoreExt
    module NilClass
      def try(*args, &)
        return if args.empty?

        public_send(*args, &) if respond_to? args.first
      end
    end
  end
end

NilClass.prepend Mojo::CoreExt::NilClass
