module Mojo
  module Hash
    #
    module Mergeable
      def deep_merge(other)
        __merge = lambda do |_, a, b|
          a.is_a?(Hash) && b.is_a?(Hash) ? a.merge(b, &__merge) : b
        end

        merge other, &__merge
      end

      def deep_merge!(other)
        merge! deep_merge(other)
      end
    end

    # Symbolises all of hash's keys and subkeys.
    # Also allows for custom pre-processing of keys (e.g. downcasing, etc)
    # if the block is given:
    #
    # somehash.deep_symbolise { |key| key.downcase }
    #
    # Usage: either include it into global Hash class to make it available to
    #        to all hashes, or extend only your own hash objects with this
    #        module.
    #        E.g.:
    #        1) class Hash; include DeepSymbolisable; end
    #        2) myhash.extend DeepSymbolisable
    module Symbolisable
      def symbolise(&block)
        method = self.class.to_s.downcase.intern
        syms = Symbolisable::Symbolisers
        syms.respond_to?(method) ? syms.send(method, self, &block) : self
      end

      #
      module Symbolisers
        module_function

        # the primary method - symbolizes keys of the given hash,
        # preprocessing them with a block if one was given, and recursively
        # going into all nested enumerables
        def hash(h, &block)
          h.reduce({}) do |result, (key, value)|
            # Recursively deep-symbolize subhashes
            value = __recurse(value, &block)

            # Pre-process the key with a block if it was given
            key = yield key if block_given?
            # Symbolize the key string if it responds to intern
            sym_key = key.respond_to?(:intern) ? key.intern : key

            # write it back into the result and return the updated hash
            result[sym_key] = value
            result
          end
        end

        # walking over arrays and symbolizing all nested elements
        def array(ary, &block)
          ary.map { |value| __recurse(value, &block) }
        end

        # handling recursion - any Enumerable elements (except String)
        # is being extended with the module, and then symbolized
        def __recurse(value, &block)
          if value.is_a?(Enumerable) && !value.is_a?(String)
            # support for a use case without extended core Hash
            value.extend Symbolisable unless value.class.include? Symbolisable
            value = value.symbolise(&block)
          end

          value
        end
      end
    end
  end
end

Hash.class_exec do
  include Mojo::Hash::Mergeable
  include Mojo::Hash::Symbolisable
end
