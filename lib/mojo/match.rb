# frozen_string_literal: true

module Mojo
  module Match
    def match(matches = {}, &block)
      Matcher.__match :itself, matches, &block
    end

    def match_class(matches = {}, &block)
      Matcher.__match :class, matches, &block
    end

    module Matcher
      def __match(type, matches = {})
        default_proc = matches.delete(:default_proc)
        matches.default_proc = default_proc if default_proc
        matches.default_proc ||= proc { |_, k| k }

        yielded = block_given? ? yield : nil
        (matched = matches[yielded.__send__(type)]).is_a?(Proc) ? matched.call(yielded) : matched
      end

      module_function :__match
    end
  end
end

include Mojo::Match
