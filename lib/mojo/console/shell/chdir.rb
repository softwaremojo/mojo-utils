# frozen_string_literal: true

module Mojo
  module Console
    module Shell
      def chdir(target = ENV['HOME'])
        Dir.chdir(target.strip)
        "Directory changed to #{Dir.pwd}"
      end
    end
  end
end
