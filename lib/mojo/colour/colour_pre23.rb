# frozen_string_literal: true

require 'yaml'
require_relative '../object/try_pre23'
require_relative '../hash/accessible'
require_relative '../global'

module Mojo
  module Colour
    def self.included(base)
      base.extend(ClassMethods)
    end

    COLOURS = YAML.load(File.read(File.dirname(__FILE__) + '/../../../data/colours.yml')) # rubocop:disable Security/YAMLLoad
    COLOURS.instance_exec { extend Mojo::Hash::Accessible }

    ANSI_COLOURS = COLOURS.select { |_k, v| v[:ansi] }.tap do |c|
      c.each { |k, v| c[k] = COLOURS[v[:ansi]] if v[:ansi].is_a? ::Symbol }
    end

    FISH_COLOURS = COLOURS.select { |_k, v| v[:fish] }.tap do |c|
      c.each { |k, v| c[k] = COLOURS[v[:fish]] if v[:fish].is_a? ::Symbol }
    end

    ANSI_COLOURS.keys.each do |c|
      define_method(c)            { |*args| apply_colour  c, args[0] }
      define_method("mojo_#{c}")  { |*args| apply_colour  c, args[0] }
      define_method("#{c}!")      { |*args| apply_colour! c, args[0] }
      define_method("mojo_#{c}!") { |*args| apply_colour! c, args[0] }
    end

    # Normalize
    N = ->(f) { (f / 255.0).round(6) }

    ATTRS = {
      alpha:      ->(r, g, b) { N[(2 * r - g - b) / 2] },
      beta:       ->(_, g, b) { N[(g - b)] * Math.sqrt(3) / 2 },
      y601:       ->(r, g, b) { N[0.2990 * r + 0.5870 * g + 0.1140 * b] },
      y709:       ->(r, g, b) { N[0.2126 * r + 0.7152 * g + 0.0722 * b] },
      intensity:  ->(r, g, b) { N[(r + g + b) / 3.0] },
      luma:       ->(*rgb) { ATTRS[:y601][*rgb] },
      luminance:  ->(*rgb) { ATTRS[:luma][*rgb] },
      lightness:  ->(*rgb) { N[(rgb.max + rgb.min) / 2] },
      saturation: ->(*rgb) { ATTRS[:s_hsl][*rgb] },
      v:          ->(*rgb) { N[rgb.max] },
      v_min:      ->(*rgb) { N[rgb.min] },
      chroma:     ->(*rgb) { N[rgb.max - rgb.min] },
      chroma2:    ->(*rgb) { Math.sqrt(ATTRS[:alpha][*rgb]**2 + ATTRS[:beta][*rgb]**2) },

      hue: lambda do |r, g, b|
        c = ATTRS[:chroma][r, g, b]
        return if c.zero?

        h = ->(om, nom, denom) { 60 * (om + nom.to_f / denom).abs }

        # rubocop:disable all
        r >= g && g >= b ? h[ 0, g - b, r - b] :
        g >  r && r >= b ? h[-2, r - b, g - b] :
        g >= b && b >  r ? h[ 2, b - r, g - r] :
        b >  g && g >  r ? h[-4, g - r, b - r] :
        b >  r && r >= g ? h[ 4, r - g, b - g] :
                           h[-6, b - g, r - g]
        # rubocop:enable all
      end,

      hue2: lambda do |*rgb|
        if ATTRS[:chroma][*rgb].positive?
          a = 180 * Math.atan2(ATTRS[:beta][*rgb], ATTRS[:alpha][*rgb]) / Math::PI
          a.negative? ? a + 360 : a
        end
      end,

      s_hsi: lambda do |*rgb|
        (c = ATTRS[:chroma][*rgb]).positive? ? 1 - ATTRS[:v_min][*rgb] / ATTRS[:intensity][*rgb] : c
      end,

      s_hsl: lambda do |*rgb|
        (c = ATTRS[:chroma][*rgb]).positive? ? c / (1 - (2 * ATTRS[:lightness][*rgb] - 1).abs) : c
      end,

      s_hsv: lambda do |*rgb|
        (c = ATTRS[:chroma][*rgb]).positive? ? c / ATTRS[:v][*rgb] : c
      end
    }.freeze

    ATTRS.each do |attr, p|
      define_method(attr) do
        case self
        when ::Array            then map { |e| e.try(attr) }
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
        Mojo::Global.colour = f && capable?
      end

      def colour?
        Mojo::Global.colour = capable? if Mojo::Global.colour.nil?
        Mojo::Global.colour
      end
    end

    def colour?
      self.class.colour?
    end

    def uncolour
      case self
      when ::String then gsub(/\e\[[0-9;]+?m(.*?)\e\[0m/, '\\1')
      when ::Array  then map { |e| e.try(:uncolour) }
      else self
      end
    end

    def uncolour!
      case self
      when ::String then replace uncolour
      when ::Array  then each { |e| e.try(:uncolour!) }
      end

      self
    end

    def to_rgb
      case self
      when ::Array then map { |e| e.try(:to_rgb) }
      when ::String, ::Symbol
        key = extract_colour || downcase

        if (rgb = FISH_COLOURS[key.to_sym] || FISH_COLOURS.find { |_k, v| v[:hex] == key }.try(:last))
          rgb[:rgb].map(&:to_f)
        else
          key.to_s.sub(/^#?(\h)(\h)(\h)$/, '\1\1\2\2\3\3')
             .match(/(\h\h)(\h\h)(\h\h)/)[1, 3].map { |c| format('%d', "0x#{c}").to_f }
        end
      end
    rescue
      [0.0, 0.0, 0.0]
    end

    def coloured?
      case self
      when ::String then !!extract_colour
      when ::Array  then map { |e| e.try(:coloured?) }
      end
    end

    private

    def extract_colour
      case self
      when ::String
        if (m = match(/\e\[[01];(?<code>3[0-8])m.*?\e\[0m/))
          (c = ANSI_COLOURS.detect { |_k, v| v[:code] == m[:code].to_i }) ? c[0] : nil
        end
      when ::Array
        map { |e| e.try(:colour) }
      end
    end

    def apply_colour(name, intense = false)
      if colour?
        return case self
               when ::String, ::Symbol
                 "\e[#{intense ? 1 : 0};#{ANSI_COLOURS[name][:code]}m#{self}\e[0m"
               when ::Array
                 map { |e| e.try(name, intense) }
               end
      end

      self # unless colour?
    end

    def apply_colour!(name, intense = false)
      if colour?
        case self
        when ::String then replace __send__(name, intense)
        when ::Array  then each { |e| e.try("#{name}!", intense) }
        end
      end

      self
    end
  end
end

String.class_exec { include Mojo::Colour }
Symbol.class_exec { include Mojo::Colour }
Array.class_exec  { include Mojo::Colour }
