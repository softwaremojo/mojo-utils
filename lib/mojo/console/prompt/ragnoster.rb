# frozen_string_literal: true

require 'rainbow/refinement'

using Rainbow

module Mojo
  module Console
    module Prompt
      class Ragnoster
        SEPARATOR = ''
        DEFAULT_BG = :black
        DEFAULT_FG = :red

        def initialize(line: nil, title: nil, nesting: nil, other: nil, waiting: false)
          @line = line
          @title = title
          @nesting = nesting
          @waiting = waiting
          @other = other
          @segments = (waiting ? waiting_prompt : standard_prompt).compact
        end

        def waiting_prompt
          [
            prompt_head,
            prompt_waiting,
            prompt_title,
            prompt_other,
            prompt_nesting
          ]
        end

        def standard_prompt
          [
            prompt_head,
            prompt_line,
            prompt_title,
            prompt_other,
            prompt_nesting
          ]
        end

        def prompt_head(bg = :red, fg = :white)
          prompt content: 'λ', bg: bg, fg: fg
        end

        def prompt_line(bg = :black, fg = :white)
          prompt content: @line, bg: bg, fg: fg
        end

        def prompt_title(bg = :red, fg = :white)
          prompt content: @title, bg: bg, fg: fg
        end

        def prompt_nesting(bg = :red, fg = :white)
          prompt content: @nesting, bg: bg, fg: fg
        end

        def prompt_other(bg = :black, fg = :yellow)
          prompt content: @other, bg: bg, fg: fg
        end

        def prompt_waiting(bg = :blue, fg = :black)
          prompt content: '*', bg: bg, fg: fg
        end

        def prompt(content:, fg: DEFAULT_FG, bg: DEFAULT_BG)
          return nil unless content

          Segment.new(fg, bg, content)
        end

        def prompt_separator(segment, index)
          if index == @segments.length - 1
            SEPARATOR.fg(segment.bg)
          else
            SEPARATOR.fg(segment.bg).bg(@segments[index + 1].bg)
          end
        end

        def build_prompt
          puts '' unless @waiting

          "#{
            @segments.each_with_index.inject('') do |current_prompt, (segment, index)|
              current_prompt + segment.to_prompt + prompt_separator(segment, index)
            end
          } "
        end

        class Segment
          attr_accessor :fg, :bg, :content

          def initialize(fg, bg, content)
            @fg = fg
            @bg = bg
            @content = content
          end

          def to_prompt
            " #{@content} ".bg(bg).fg(fg)
          end
        end
      end
    end
  end
end
