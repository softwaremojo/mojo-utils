# frozen_string_literal: true

require 'mojo/damerau_levenshtein'

module Mojo
  module String
    module Distance
      extend DamerauLevenshtein

      def distance(str, block_size = 1, max_distance = 10)
        Distance.damerau_levenshtein to_s.unpack('U*'),
                                     str.to_s.unpack('U*'),
                                     block_size,
                                     max_distance
      end
    end
  end
end

String.include Mojo::String::Distance
Symbol.include Mojo::String::Distance
