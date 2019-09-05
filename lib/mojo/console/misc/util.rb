# frozen_string_literal: true

module Mojo
  module Console
    module Misc
      module Util
        class << self
          def arr
            (1..6).to_a
          end

          def hsh
            {
              foo: :bar,
              hello: :world,
              'foo' => 'bar',
              'hello' => 'world'
            }
          end

          # Copy input to clipboard
          def pbcopy(data)
            IO.popen('pbcopy', 'w') { |io| io << data }
            puts "copied `#{data}' to the clipboard"
          end

          # Paste clipboard contents
          def pbpaste
            `pbpaste`
          end

          # Open gem in Sublime Text
          def subl(name)
            abort if name.empty?
            puts `gem open --editor subl #{name}`
          end
        end
      end
    end
  end
end

# TOPLEVEL_BINDING.eval('self').extend Mojo::Console::Misc::Util
