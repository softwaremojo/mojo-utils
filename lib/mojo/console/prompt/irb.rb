# frozen_string_literal: true

require 'rainbow/refinement'

using Rainbow

module Mojo
  module Console
    module Prompt
      module_function

      def apply!
        IRB.conf.merge!(
          USE_READLINE: true,
          AUTO_INDENT: false,
          HISTORY_FILE: "#{Dir.home}/.irb-save-history}",
          SAVE_HISTORY: 1000,
          PROMPT_MODE: :INFORMATIVE,
          PROMPT: {
            SHORT: {
              PROMPT_I: "%n #{Builder::Segment::SEPARATOR * 3} ",
              PROMPT_S: '%n%l ',
              PROMPT_C: '%n   * ',
              PROMPT_N: "%n #{Builder::Segment::SEPARATOR * 3} ",
              RETURN: "#{Builder::Segment::SEPARATOR.red} %s\n"
            },
            INFORMATIVE: {
              PROMPT_I: prompt,
              PROMPT_S: short_prompt,
              PROMPT_C: short_prompt,
              PROMPT_N: short_prompt,
              RETURN: "#{Builder::Segment::SEPARATOR.red} %s\n"
            }
          }
        )
      end

      def version
        "#{ruby_version} (mojo #{Mojo.version})"
      end

      def prompt
        Builder.new(version: version, pwd: pwd) do
          segment version,  :white,  :red
          segment pwd,      :yellow, :black
          segment '%m',     :white,  :red
          time              :yellow, :black
          segment 'irb:%n', :white,  :red
        end.to_s
      end

      def short_prompt
        Builder.new(version: version, pwd: pwd) do
          segment version
          segment pwd
          segment '%m', :black, :black
          time
          segment '    *', :white, :blue
        end.to_s
      end
    end
  end
end

AmazingPrint.irb!
