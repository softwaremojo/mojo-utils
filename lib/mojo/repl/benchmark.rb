# frozen_string_literal: true

require 'mojo/repl/benchmark/quick'
require 'mojo/repl/benchmark/timer'

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Benchmark
