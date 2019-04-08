# frozen_string_literal: true

require 'mojo/repl/prompt'
require 'mojo/repl/prompt/ragnoster'

module Mojo
  module REPL
    module Prompt
      class << self
        def apply!
          ::Pry.config.prompt = [
            proc do |obj, level, pry|
              Ragnoster.new(
                line: pry.__send__(input_method).size,
                title: current_ruby,
                other: cwd,
                nesting: "#{::Pry.view_clip(obj)}#{":#{level}" unless level.zero?}"
              ).build_prompt
            end,
            proc do |obj, level, pry|
              Ragnoster.new(
                line: pry.__send__(input_method).size,
                title: current_ruby,
                other: cwd,
                nesting: "#{::Pry.view_clip(obj)}#{":#{level}" unless level.zero?}",
                waiting: true
              ).build_prompt
            end
          ]
        end

        private

        def input_method
          @input_method ||= Pry::VERSION > '0.12' ? :input_ring : :input_array
        end
      end
    end
  end
end
