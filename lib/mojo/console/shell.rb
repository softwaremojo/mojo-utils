# frozen_string_literal: true

module Mojo
  module Console
    module Shell
      delegate :pwd, to: :"Mojo::Console::Prompt"

      def cat(file = '')
        puts `cat #{file}` unless file.empty?
      end

      def chdir(target = ENV['HOME'])
        Dir.chdir(target.strip)
        null
      end

      def clear
        system 'clear'
        puts "Rails environment: #{::Rails.env}" if defined? ::Rails
        null
      end

      def dir(path = nil)
        path = path.to_s
        root = path.start_with?('/') ? '/' : Dir.pwd
        path = File.join(root, path)

        puts(
          Dir.entries(path).sort.map do |f|
            File.directory?(File.join(path, f)) ? f.blue << '/' : f
          end
        )

        null
      end

      def pbcopy(data)
        IO.popen('pbcopy', 'w') { |io| io << data }
        puts "copied to the clipboard"
        null
      end

      def pbpaste
        `pbpaste`
      end

      def subl(name = nil)
        name ||=
          begin
            yield
          rescue NameError => e
            e.message.match(/`(.*?)'/)[1]
          end

        print `gem open --editor subl #{name}`
      end
    end

    chuck(Shell).on_top
  end
end
