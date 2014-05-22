# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Benchmark

      def timer(&block)
        result = nil
        puts ::Benchmark.measure { result = block.() }
        result
      end

    end
  end
end
