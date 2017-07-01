# frozen_string_literal: true

module Mojo
  module IRB
    module Shell
      def dir
        puts(Dir.entries(Dir.pwd).sort.map { |f| File.directory?(f) ? f.to_sym.blue << '/' : f })
      end
    end
  end
end
