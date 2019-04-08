# frozen_string_literal: true

module Mojo
  module REPL
    module Shell
      def clear
        system 'clear'
        defined?(::Rails) ? "Rails environment: #{::Rails.env}" : 'No rails environment'
      end
    end
  end
end
