# frozen_string_literal: true

require "minitest/assertions"
require "rainbow"

module Minitest
  module Assertions
    NL = '\n'
    START = '\A'
    FINISH = '\z'
    COL = ->(n) { "\\e\\[#{n}m" }
    BLANK = COL[0]
    RED = COL[31]
    YELLOW = COL[33]
    WHITE = COL[37]
    FILE = __FILE__.sub(/.*?(?=test)/, "")
    METHOD = 'block(?: \(\d+ levels\))? in (?:Minitest::Assertions#)?assert_shout'

    TITLE_LEFT = "#{RED}┏━#{BLANK} #{YELLOW}".freeze
    TITLE_RIGHT = "#{BLANK} #{RED}━+┓#{BLANK}".freeze
    TITLE = "#{START}#{NL}#{TITLE_LEFT}.*?#{TITLE_RIGHT}".freeze

    BODY_LEFT = "#{RED}┃ #{BLANK} #{WHITE}".freeze
    BODY_RIGHT = "#{BLANK} #{RED} +┃#{BLANK}".freeze
    BODY = "#{BODY_LEFT} +.*? +#{BODY_RIGHT}".freeze

    FOOTER_LEFT = "#{RED}┗━+#{BLANK} #{YELLOW}".freeze
    FOOTER_RIGHT = "#{BLANK} #{RED}━┛#{BLANK}".freeze
    FOOTER_CONTENT = "#{FILE} #{RED}━#{BLANK}#{YELLOW} " \
                     "\\d+ #{RED}━#{BLANK}#{YELLOW} #{METHOD}".freeze
    FOOTER = "#{FOOTER_LEFT}#{FOOTER_CONTENT}#{FOOTER_RIGHT}" \
             "#{NL}#{NL}#{FINISH}".freeze

    def assert_shout(content, title: nil)
      with_shout_colour do
        assert_output shout_content(content, title) do
          yield.shout
        end
      end
    end

    def shout_content(content, title = nil)
      /#{
        [
          prepare_title(title),
          content_line(nil),
          prepare_shout(content),
          content_line(nil),
          caller_locations(1, 1)[0].path.match(FILE) ? FOOTER : nil
        ].join(NL)
      }/m
    end

    private

    def with_shout_colour
      colour_enabled = Rainbow.enabled
      Rainbow.enabled = true
      yield
    ensure
      Rainbow.enabled = colour_enabled
    end

    def prepare_title(content)
      return TITLE unless content

      if content.is_a? Regexp
        top_content_line content
      else
        top_content_line Regexp.quote(content)
      end
    end

    def prepare_shout(content)
      if content.is_a? Regexp
        content_line content
      else
        content.split("\n").map do |line|
          content_line Regexp.quote(line)
        end.join(NL)
      end
    end

    def top_content_line(str)
      [START, NL, TITLE_LEFT, str, TITLE_RIGHT].join
    end

    def content_line(str)
      [BODY_LEFT, str, BODY_RIGHT].join
    end
  end
end
