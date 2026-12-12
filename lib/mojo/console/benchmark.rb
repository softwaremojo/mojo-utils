# frozen_string_literal: true

require 'benchmark'

module Mojo
  module Console
    # Timing from the prompt, for when a question is too small to deserve a
    # benchmark script.
    module Benchmark
      # Runs the block +reps+ times under +Benchmark.bmbm+, whose rehearsal pass
      # keeps warm-up and GC from skewing a one-off measurement. Returns nil so
      # the REPL doesn't echo the report object after printing it.
      def quick(reps = 100, &)
        ::Benchmark.bmbm { |b| b.report { reps.times(&) } }
        nil
      end

      # Times a single run. Use it when the block is slow, or has side effects
      # you only want once.
      def timer(&)
        puts ::Benchmark.measure(&)
      end
    end
  end
end

top_level.extend Mojo::Console::Benchmark
