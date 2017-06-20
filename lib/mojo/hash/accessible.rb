# frozen_string_literal: true

module Mojo
  module Hash
    module Accessible
      def method_missing(method)
        key?(method) ? self[method] : super
      end

      def respond_to_missing?(method, include_private = false)
        key?(method) ? true : super
      end
    end
  end
end

Hash.class_exec { include Mojo::Hash::Accessible }
