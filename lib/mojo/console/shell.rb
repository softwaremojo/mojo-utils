# frozen_string_literal: true

module Mojo
  module Console
    module Shell
      def cat(file = '')
        puts `cat #{file}` unless file.empty?
      end

      def chdir(target = ENV['HOME'])
        Dir.chdir(target.strip)
        "Directory changed to #{Dir.pwd}"
      end

      def clear
        system 'clear'
        "Rails environment: #{::Rails.env}" if defined? ::Rails
      end

      def dir
        puts(
          Dir.entries(Dir.pwd).sort.map do |f|
            File.directory?(f) ? f.blue << '/' : f
          end
        )
      end

      delegate :pwd, to: :"Mojo::Console::Prompt"
    end

    chuck(Shell).on_top
  end
end
