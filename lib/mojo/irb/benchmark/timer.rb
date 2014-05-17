module Mojo
  module IRB
    module Benchmark
      def timer(&block)
        result = nil
        puts Benchmark.measure { result = block.() }
        result
      end
    end
  end
end
