# frozen_string_literal: true

module Mojo
  module REPL
    module Benchmark
      def timer
        puts(::Benchmark.measure { yield })
      end
    end
  end
end
