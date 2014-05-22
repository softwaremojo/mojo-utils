require_relative '../damerau_levenshtein'

# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
    module Distance

      extend DamerauLevenshtein

      def distance(str, block_size = 1, max_distance = 10)
        Distance.damerau_levenshtein self.to_s.unpack('U*'),
                                     str.to_s.unpack('U*'),
                                     block_size,
                                     max_distance
      end

    end
  end
end

String.class_exec { include Mojo::String::Distance }
Symbol.class_exec { include Mojo::String::Distance }
