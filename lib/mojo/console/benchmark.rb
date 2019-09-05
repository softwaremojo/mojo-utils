# frozen_string_literal: true

require 'mojo/console/benchmark/quick'
require 'mojo/console/benchmark/timer'

TOPLEVEL_BINDING.eval('self').extend Mojo::Console::Benchmark
