# frozen_string_literal: true

module Mojo
  module CoreExt
    module DelegateClass
      def DelegateClass(superclass) # rubocop:disable Naming/MethodName
        super.tap do |klass|
          klass.module_eval do
            undef_method :shout rescue nil
            undef_method :out rescue nil

            def out(*args, &block)
              Mojo::Shouter::Shout.out self, *args, &block
            end
            alias_method :shout, :out
          end
        end
      end
    end
  end
end

chuck(Mojo::CoreExt::DelegateClass).on_top
