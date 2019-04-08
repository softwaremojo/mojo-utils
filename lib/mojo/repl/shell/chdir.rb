# frozen_string_literal: true

module Mojo
  module REPL
    module Shell
      def chdir(target = ENV['HOME'])
        Dir.chdir(target.strip)
        "Directory changed to #{Dir.pwd}"
      end
    end
  end
end
