# frozen_string_literal: true

module Mojo
  module Hash
    module DeepMergeable
      def deep_merge(other)
        merger = lambda do |_, a, b|
          a.is_a?(Hash) && b.is_a?(Hash) ? a.merge(b, &merger) : b
        end

        merge(other, &merger)
      end

      def deep_merge!(other)
        merge!(deep_merge(other))
      end
    end
  end
end

Hash.class_exec { include Mojo::Hash::DeepMergeable }
