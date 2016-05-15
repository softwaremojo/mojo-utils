# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Benchmark

      def timer
        puts ::Benchmark.measure { yield }
      end

    end
  end
end
