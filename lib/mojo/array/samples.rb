# :nodoc:
module Mojo
  # :nodoc:
  module Array
    # :nodoc:
    module Samples

      def samples(n = 1)
        raise ArgumentError, 'negative argument' if n < 0

        (1..n).map do
          select.with_index { |_, i|
            rand(2**size)[i] == 1
          }.tap { |a|
            a << sample if a.empty?
          }
        end
      end

    end
  end
end

Array.class_exec { include Mojo::Array::Samples }
