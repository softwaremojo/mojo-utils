# frozen_string_literal: true

module Mojo
  module String
    module Match
      def match?(pattern)
        !!match(pattern)
      end
    end
  end
end

String.class_exec { include Mojo::String::Match } unless ''.respond_to? :match?
