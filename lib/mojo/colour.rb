require_relative 'object/try'
require_relative 'hash/accessible'

# :nodoc:
module Mojo
  # :nodoc:
  module Colour
    def self.included(base)
      base.extend(ClassMethods)
    end

    COLOURS = Marshal.load(File.binread(File.dirname(__FILE__) + '/../../data/colours.dat'))
    COLOURS.instance_exec { extend Mojo::Hash::Accessible }

    ANSI_COLOURS = COLOURS.select { |k, v| v[:ansi] }.tap do |c|
      c.each { |k, v| c[k] = COLOURS[v[:ansi]] if v[:ansi].is_a? ::Symbol }
    end

    FISH_COLOURS = COLOURS.select { |k, v| v[:fish] }.tap do |c|
      c.each { |k, v| c[k] = COLOURS[v[:fish]] if v[:fish].is_a? ::Symbol }
    end

    ANSI_COLOURS.keys.each do |c|
      define_method(c)              { |*args| apply_colour  c, args[0] }
      define_method("mojo_#{ c }")  { |*args| apply_colour  c, args[0] }
      define_method("#{ c }!")      { |*args| apply_colour! c, args[0] }
      define_method("mojo_#{ c }!") { |*args| apply_colour! c, args[0] }
    end

    # Normalize
    N = proc { |f| (f / 255.0).round(6) }

    ATTRS = {
      alpha:      proc { |r, g, b| N[(2 * r - g - b) / 2] },
      beta:       proc { |r, g, b| N[(g - b)] * Math.sqrt(3) / 2 },
      y601:       proc { |r, g, b| N[0.2990 * r + 0.5870 * g + 0.1140 * b] },
      y709:       proc { |r, g, b| N[0.2126 * r + 0.7152 * g + 0.0722 * b] },
      intensity:  proc { |r, g, b| N[(r + g + b) / 3.0] },
      luma:       proc { |*rgb| ATTRS[:y601][*rgb] },
      luminance:  proc { |*rgb| ATTRS[:luma][*rgb] },
      lightness:  proc { |*rgb| N[(rgb.max + rgb.min) / 2] },
      saturation: proc { |*rgb| ATTRS[:s_hsl][*rgb] },
      v:          proc { |*rgb| N[rgb.max] },
      v_min:      proc { |*rgb| N[rgb.min] },
      chroma:     proc { |*rgb| N[rgb.max - rgb.min] },
      chroma2:    proc { |*rgb| Math.sqrt(ATTRS[:alpha][*rgb]**2 + ATTRS[:beta][*rgb]**2) },

      hue: proc do |r, g, b|
        c = ATTRS[:chroma][r, g, b]
        h = proc { |om, nom, denom| 60 * (om + nom.to_f / denom).abs }

        # Breaking style guidelines because this seems easier on the eyes
        if c == 0;                nil
        elsif r >= g && g >= b;   h[ 0, g - b, r - b]
        elsif g >  r && r >= b;   h[-2, r - b, g - b]
        elsif g >= b && b >  r;   h[ 2, b - r, g - r]
        elsif b >  g && g >  r;   h[-4, g - r, b - r]
        elsif b >  r && r >= g;   h[ 4, r - g, b - g]
        else #r >= b && b >  g
                                  h[-6, b - g, r - g]
        end
      end,

      hue2: proc do |*rgb|
        if ATTRS[:chroma][*rgb] > 0
          a = 180 * Math.atan2(ATTRS[:beta][*rgb], ATTRS[:alpha][*rgb]) / Math::PI
          a < 0 ? a + 360 : a
        else
          nil
        end
      end,

      s_hsi: proc do |*rgb|
        c = ATTRS[:chroma][*rgb]
        c > 0 ? 1 - ATTRS[:v_min][*rgb] / ATTRS[:intensity][*rgb] : c
      end,

      s_hsl: proc do |*rgb|
        c = ATTRS[:chroma][*rgb]
        c > 0 ? c / (1 - (2 * ATTRS[:lightness][*rgb] - 1).abs) : c
      end,

      s_hsv: proc do |*rgb|
        c = ATTRS[:chroma][*rgb]
        c > 0 ? c / ATTRS[:v][*rgb] : c
      end
    }

    ATTRS.each do |attr, p|
      define_method(attr) do
        case self
        when ::Array            then map { |e| e.try attr }
        when ::String, ::Symbol then p[*to_rgb]
        end
      end
    end

    module ClassMethods
      # From AwesomePrint.colorize? by Michael Dvorkin
      # https://github.com/michaeldv/awesome_print/blob/master/lib/awesome_print/inspector.rb
      def capable?
        STDOUT.tty? && (ENV['TERM'] && ENV['TERM'] != 'dumb' || ENV['ANSICON'])
      end

      def colour=(f)
        @@colour = f && self.capable?
      end

      def colour?
        @@colour = self.capable? unless defined? @@colour
        @@colour
      end
    end

    def colour?
      self.class.colour?
    end

    def uncolour
      case self
      when ::String then gsub(/\e\[[0-9;]+?m(.*?)\e\[0m/, '\\1')
      when ::Array  then map { |e| e.try :uncolour }
      else self
      end
    end

    def uncolour!
      case self
      when ::String then replace uncolour
      when ::Array  then each { |e| e.try :uncolour! }
      end

      self
    end

    def to_rgb
      case self
      when ::Array then map { |e| e.try :to_rgb }
      when ::String, ::Symbol
        key = extract_colour || downcase

        if (rgb = FISH_COLOURS[key.to_sym] || FISH_COLOURS.find { |k, v| v[:hex] == key }.try(:last))
          rgb[:rgb].map(&:to_f)
        else
          (key = key.to_s).sub!(/^#?(\h)(\h)(\h)$/, '\1\1\2\2\3\3')
          rgb = key.match(/(\h\h)(\h\h)(\h\h)/)[1, 3].map { |c| ('%d' % "0x#{ c }").to_f }
        end
      end
    rescue
      [0.0, 0.0, 0.0]
    end

    def coloured?
      case self
      when ::String then !!extract_colour
      when ::Array  then map { |e| e.try :coloured? }
      end
    end

    private

    def extract_colour
      case self
      when ::String
        if (m = match(/\e\[[01];(?<code>3[0-8])m.*?\e\[0m/))
          c = ANSI_COLOURS.detect { |k, v| v[:code] == m[:code].to_i }
          c ? c[0] : nil
        end
      when ::Array
        map { |e| e.try :colour }
      end
    end

    def apply_colour(name, intense = false)
      return case self
             when ::String, ::Symbol
               code = ANSI_COLOURS[name][:code]
               "\e[#{ intense ? 1 : 0 };#{ code }m#{ self }\e[0m"
             when ::Array
               map { |e| e.try name, intense }
             end if colour?

      self # unless colour?
    end

    def apply_colour!(name, intense = false)
      case self
      when ::String then replace send(name, intense)
      when ::Array  then each { |e| e.try "#{ name }!", intense }
      end if colour?

      self
    end
  end
end

String.class_exec { include Mojo::Colour }
Symbol.class_exec { include Mojo::Colour }
Array.class_exec  { include Mojo::Colour }
