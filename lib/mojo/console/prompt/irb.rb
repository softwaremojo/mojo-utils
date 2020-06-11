# frozen_string_literal: true

require 'mojo/console/prompt'
require 'mojo/console/prompt/ragnoster'

using Rainbow

module Mojo
  module Console
    module Prompt
      CHAR = Ragnoster::SEPARATOR

      class << self
        def apply! # rubocop:disable Metrics/MethodLength
          ::IRB.conf[:PROMPT][:SHORT] = {
            PROMPT_I: "%n #{CHAR * 3} ",
            PROMPT_S: '%n%l ',
            PROMPT_C: '%n   * ',
            PROMPT_N: "%n #{CHAR * 3} ",
            RETURN: "#{CHAR.red} %s\n"
          }

          ::IRB.conf[:PROMPT][:INFORMATIVE] = {
            PROMPT_I: prompt,
            PROMPT_S: short_prompt,
            PROMPT_C: short_prompt,
            PROMPT_N: short_prompt,
            RETURN: "#{CHAR.red} %s\n"
          }

          ::IRB.conf[:USE_READLINE] = true
          ::IRB.conf[:AUTO_INDENT]  = false
          ::IRB.conf[:HISTORY_FILE] = "#{ENV['HOME']}/.irb-save-history"
          ::IRB.conf[:SAVE_HISTORY] = 1000
          ::IRB.conf[:PROMPT_MODE] = :INFORMATIVE
        end

        def prompt
          Ragnoster.new(
            line: '%n',
            title: current_ruby,
            other: cwd,
            nesting: '%m:%i'
          ).build_prompt
        end

        def short_prompt
          Ragnoster.new(waiting: true).build_prompt
        end

        def options
          {
            line: '%n',
            title: current_ruby,
            other: cwd,
            nesting: '%m:%i'
          }
        end

        def size(str = prompt)
          str.gsub(/\e\[.*?m/, '').size
        end
      end
    end
  end
end
