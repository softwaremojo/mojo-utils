# frozen_string_literal: true

module Mojo
  module Array
    module Samples
      def samples(n = 1)
        raise ArgumentError, 'negative argument' if n.negative?

        (1..n).map do
          select.with_index { |_, i| rand(2**size)[i] == 1 }
                .tap { |a| a << sample if a.empty? }
        end
      end
    end
  end
end

Array.include Mojo::Array::Samples
