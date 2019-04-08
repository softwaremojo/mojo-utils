# frozen_string_literal: true

module Mojo
  module REPL
    module Shell
      def dir
        puts(Dir.entries(Dir.pwd).sort.map { |f| File.directory?(f) ? f.blue << '/' : f })
      end
    end
  end
end
