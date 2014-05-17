# :nodoc:
module Mojo
  # :nodoc:
  module Hash
    # :nodoc:
    module DeepMergeable
      def deep_merge(other)
        __merge = -> (_, a, b) do
          a.is_a?(Hash) && b.is_a?(Hash) ? a.merge(b, &__merge) : b
        end

        merge(other, &__merge)
      end

      def deep_merge!(other)
        merge!(deep_merge(other))
      end
    end
  end
end

Hash.class_exec { include Mojo::Hash::DeepMergeable }
