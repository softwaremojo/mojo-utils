module Mojo
  module Colour
    # TODO: Make to_colour check if a string has had colour applied
    #       before looking at the word.
    #       Also, get to_colour working for arrays.
    ANSI_COLOURS = {
      black:   [  0,   0,   0],
      red:     [255,   0,   0],
      green:   [  0, 255,   0],
      yellow:  [255, 255,   0],
      blue:    [  0,   0, 255],
      magenta: [255,   0, 255],
      cyan:    [  0, 255, 255],
      white:   [255, 255, 255],
    }

    FISH_COLOURS = Hash[ANSI_COLOURS.keys.zip(ANSI_COLOURS.map { |k, v| { ansi: k, fish: v } })]
    FISH_COLOURS[:brown]  = { ansi: :yellow,  fish: [114, 80, 0] }
    FISH_COLOURS[:purple] = { ansi: :magenta, fish: ANSI_COLOURS[:magenta] }
    FISH_COLOURS[:normal] = { ansi: :white,   fish: ANSI_COLOURS[:white] }

    COLOUR_ATTRIBUTES = {
      y601:      proc { |r, g, b| 0.3  * r + 0.59 * g + 0.11 * b },
      y709:      proc { |r, g, b| 0.21 * r + 0.72 * g + 0.07 * b },
      luminance: proc { |*values| COLOUR_ATTRIBUTES[:y601][*values] },
      avg:       proc { |r, g, b| (r + g + b) / 3.0 },
      chroma:    proc { |*values| values.max - values.min },
      v:         proc { |*values| values.max },

      # TODO: document this!
      hue:       proc do |r, g, b|
        r, g, b = [r, g, b].map(&:to_f)

        c = COLOUR_ATTRIBUTES[:chroma][r, g, b]
        h = proc { |c, n, d| 60 * (c + n / d).abs }

        if c == 0; c
        elsif r >= g && g >= b; h[ 0, g - b, r - b]
        elsif g >  r && r >= b; h[-2, r - b, g - b]
        elsif g >= b && b >  r; h[ 2, b - r, g - r]
        elsif b >  g && g >  r; h[-4, g - r, b - r]
        elsif b >  r && r >= g; h[ 4, r - g, b - g]
        else                    h[-6, b - g, r - g] # r >= b && b > g
        end
      end
    }

    ANSI_COLOURS.keys.each do |c|
      define_method(c) { |*args| colour c, args[0] }
      define_method("#{ c }!") { |*args| colour! c, args[0] }
    end

    COLOUR_ATTRIBUTES.keys.each do |attr|
      define_method(attr) { colour_attribute attr }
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

    def to_colour
      key = self.downcase

      if (colour = FISH_COLOURS[key.to_sym])
        colour = colour[:fish]
      else
        key.sub!(/^#?(\h)(\h)(\h)$/, '\1\1\2\2\3\3')
        colour = key.match(/(\h\h)(\h\h)(\h\h)/)[1,3].map { |c| ('%d' % "0x#{ c }").to_i }
      end
    rescue
      [0, 0, 0]
    end

    private

    def colour(name, intense = false)
      return case self
             when String, Symbol
               code = 30 + ANSI_COLOURS.keys.index(name)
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

    def colour_attribute(type)
      COLOUR_ATTRIBUTES[type][*self.to_colour]
    end
  end
end

String.class_exec { include Mojo::Colour; extend Mojo::Colour }
Symbol.class_exec { include Mojo::Colour; extend Mojo::Colour }
Array.class_exec  { include Mojo::Colour; extend Mojo::Colour }
