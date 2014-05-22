# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Benchmark

      def quick(reps = 100, &block)
        nil.tap { ::Benchmark.bmbm { |b| b.report { reps.times(&block) } } }
      end

    end
  end
end
