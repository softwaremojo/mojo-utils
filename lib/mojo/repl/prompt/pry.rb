# frozen_string_literal: true

require 'mojo/repl/prompt'
require 'mojo/repl/prompt/ragnoster'

module Mojo
  module REPL
    module Prompt
      def self.apply!
        ::Pry.config.prompt = [
          proc do |obj, level, pry|
            Ragnoster.new(
              line: pry.input_ring.size,
              title: current_ruby,
              other: cwd,
              nesting: "#{::Pry.view_clip(obj)}#{":#{level}" unless level.zero?}"
            ).build_prompt
          end,
          proc do |obj, level, pry|
            Ragnoster.new(
              line: pry.input_ring.size,
              title: current_ruby,
              other: cwd,
              nesting: "#{::Pry.view_clip(obj)}#{":#{level}" unless level.zero?}",
              waiting: true
            ).build_prompt
          end
        ]
      end
    end
  end
end
