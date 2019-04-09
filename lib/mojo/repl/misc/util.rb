# frozen_string_literal: true

module Mojo
  module REPL
    module Misc
      module Util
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

        def pbcopy(data)
          IO.popen('pbcopy', 'w') { |io| io << data }
          puts "copied `#{data}' to the clipboard"
        end

        def pbpaste
          `pbpaste`
        end

        def subl(name = nil)
          name ||= begin
            yield
          rescue NameError => e
            e.message.match(/`(.*?)'/)[1]
          end

          puts `gem open --editor subl #{name}`
        end
      end
    end
  end
end

TOPLEVEL_BINDING.eval('self').extend Mojo::REPL::Misc::Util
