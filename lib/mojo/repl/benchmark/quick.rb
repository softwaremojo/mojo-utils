# frozen_string_literal: true

module Mojo
  module REPL
    module Benchmark
      def quick(reps = 100, &block)
        nil.tap { ::Benchmark.bmbm { |b| b.report { reps.times(&block) } } }
      end
    end
  end
end
