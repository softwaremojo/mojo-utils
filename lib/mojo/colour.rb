module Mojo
  module Colour
    COLOURS = %w(black red green yellow blue magenta cyan white)

    COLOURS.each do |c|
      define_method(c) { |*args| colour c, args[0] }
      define_method("#{ c }!") { |*args| colour! c, args[0] }
    end

    # From AwesomePrint.colorize? by Michael Dvorkin
    # https://github.com/michaeldv/awesome_print/blob/master/lib/awesome_print/inspector.rb
    def self.capable?
      STDOUT.tty? && (ENV['TERM'] && ENV['TERM'] != 'dumb' || ENV['ANSICON'])
    end

    @@colour = capable?

    def self.colour=(f)
      @@colour = f && capable?
    end

    def self.colour?
      @@colour
    end

    def colour?
      @@colour
    end

    def uncolour
      case self
      when String then gsub(/\e\[[0-9;]+?m(.*?)\e\[0m/, '\\1')
      when Array  then map { |e| e.uncolour if e }
      else self
      end
    end

    def uncolour!
      case self
      when String then replace uncolour
      when Array  then each { |e| e.uncolour! if e }
      end

      self
    end

    private

    def colour(name, intense = false)
      return case self
             when String, Symbol
               code = 30 + COLOURS.index(name)
               "\e[#{ intense ? 1 : 0 };#{ code }m#{ self }\e[0m"
             when Array
               map { |e| e.send name, intense if e }
             end if colour?

      self
    end

    def colour!(name, intense = false)
      case self
      when String then replace send(name, intense)
      when Array  then each { |e| e.send "#{ name }!", intense if e }
      end if colour?

      self
    end
  end
end

String.class_exec { include Mojo::Colour }
Symbol.class_exec { include Mojo::Colour }
Array.class_exec  { include Mojo::Colour }
