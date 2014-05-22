require 'minitest/autorun'
require File.dirname(__FILE__) + '/../../lib/mojo/colour'
require 'minitest/pride'

  ATTRS =      %i( red    green   blue     hue    hue2   chroma  chroma2    v     luma   lightness intensity  y601   y709    s_hsv   s_hsl   s_hsi)
COLOURS = Hash[{
    'white' => %w(1.000   1.000   1.000     n/a     n/a   0.000   0.000   1.000   1.000    1.000     1.000   1.000   1.000   0.000   0.000   0.000),
     '#fff' => %w(1.000   1.000   1.000     n/a     n/a   0.000   0.000   1.000   1.000    1.000     1.000   1.000   1.000   0.000   0.000   0.000),
  '#ffffff' => %w(1.000   1.000   1.000     n/a     n/a   0.000   0.000   1.000   1.000    1.000     1.000   1.000   1.000   0.000   0.000   0.000),
  '#808080' => %w(0.500   0.500   0.500     n/a     n/a   0.000   0.000   0.500   0.500    0.500     0.500   0.500   0.500   0.000   0.000   0.000),
    'black' => %w(0.000   0.000   0.000     n/a     n/a   0.000   0.000   0.000   0.000    0.000     0.000   0.000   0.000   0.000   0.000   0.000),
     '#000' => %w(0.000   0.000   0.000     n/a     n/a   0.000   0.000   0.000   0.000    0.000     0.000   0.000   0.000   0.000   0.000   0.000),
  '#000000' => %w(0.000   0.000   0.000     n/a     n/a   0.000   0.000   0.000   0.000    0.000     0.000   0.000   0.000   0.000   0.000   0.000),
      'red' => %w(1.000   0.000   0.000     0.0     0.0   1.000   1.000   1.000   0.299    0.500     0.333   0.299   0.210   1.000   1.000   1.000),
     '#f00' => %w(1.000   0.000   0.000     0.0     0.0   1.000   1.000   1.000   0.299    0.500     0.333   0.299   0.210   1.000   1.000   1.000),
  '#ff0000' => %w(1.000   0.000   0.000     0.0     0.0   1.000   1.000   1.000   0.299    0.500     0.333   0.299   0.210   1.000   1.000   1.000),
   'yellow' => %w(1.000   1.000   0.000    60.0    60.0   1.000   1.000   1.000   0.886    0.500     0.667   0.886   0.930   1.000   1.000   1.000),
     '#ff0' => %w(1.000   1.000   0.000    60.0    60.0   1.000   1.000   1.000   0.886    0.500     0.667   0.886   0.930   1.000   1.000   1.000),
  '#ffff00' => %w(1.000   1.000   0.000    60.0    60.0   1.000   1.000   1.000   0.886    0.500     0.667   0.886   0.930   1.000   1.000   1.000),
  '#bfbf00' => %w(0.750   0.750   0.000    60.0    60.0   0.750   0.750   0.750   0.664    0.375     0.500   0.664   0.695   1.000   1.000   1.000),
  '#008000' => %w(0.000   0.500   0.000   120.0   120.0   0.500   0.500   0.500   0.296    0.250     0.167   0.293   0.361   1.000   1.000   1.000),
  '#80ffff' => %w(0.500   1.000   1.000   180.0   180.0   0.500   0.500   1.000   0.850    0.750     0.833   0.850   0.895   0.500   1.000   0.400),
  '#8080ff' => %w(0.500   0.500   1.000   240.0   240.0   0.500   0.500   1.000   0.557    0.750     0.667   0.557   0.537   0.500   1.000   0.250),
  '#bf40bf' => %w(0.750   0.250   0.750   300.0   300.0   0.500   0.500   0.750   0.457    0.500     0.583   0.457   0.390   0.667   0.500   0.571),
  '#a0a424' => %w(0.628   0.643   0.142    61.8    61.5   0.501   0.494   0.643   0.581    0.393     0.471   0.581   0.605   0.779   0.638   0.699),
  '#411bea' => %w(0.255   0.104   0.918   251.1   250.0   0.814   0.750   0.918   0.242    0.511     0.426   0.242   0.194   0.887   0.832   0.752),
  '#1eac41' => %w(0.116   0.675   0.255   134.9   133.8   0.559   0.504   0.675   0.460    0.396     0.349   0.460   0.528   0.828   0.703   0.663),
  '#f0c80e' => %w(0.941   0.785   0.053    49.5    50.5   0.888   0.821   0.941   0.748    0.497     0.593   0.748   0.766   0.944   0.890   0.907),
  '#b430e5' => %w(0.704   0.187   0.897   283.7   284.8   0.710   0.636   0.897   0.423    0.542     0.596   0.423   0.350   0.792   0.775   0.686),
  '#ed7651' => %w(0.931   0.463   0.316    14.3    13.1   0.612   0.556   0.931   0.586    0.624     0.570   0.586   0.551   0.658   0.812   0.443),
  '#fef888' => %w(0.998   0.974   0.532    56.9    57.4   0.463   0.451   0.998   0.931    0.765     0.835   0.931   0.947   0.467   0.983   0.363),
  '#19cb97' => %w(0.099   0.795   0.591   162.4   163.4   0.696   0.620   0.795   0.564    0.447     0.495   0.564   0.635   0.875   0.779   0.800),
  '#362698' => %w(0.211   0.149   0.597   248.3   247.3   0.448   0.420   0.597   0.219    0.373     0.319   0.219   0.193   0.750   0.601   0.533),
  '#7e7eb8' => %w(0.495   0.493   0.721   240.0   240.0   0.228   0.227   0.721   0.520    0.607     0.570   0.520   0.509   0.316   0.290   0.135)
}.map { |k, v| [k, Hash[ATTRS.zip v]] }]

5.times { ATTRS.shift }

COLOURS.each do |colour, v|
  v.each do |k, attr|
    v[k] = if %i(red green blue).include? k
             (attr.to_f * 255).round.to_f
           elsif attr == 'n/a'
             nil
           else
             attr.to_f
           end
  end
end

describe Mojo::Colour do
  let(:colours) { %i(black red green yellow blue magenta cyan white) }
  let(:dp) { -> (f) { f.to_s.size - f.to_s.index('.') - 1 } }

  COLOURS.each do |colour, v|
    describe colour do
      it 'returns an array of rgb values' do
        colour.to_rgb.must_equal [v[:red], v[:green], v[:blue]]
      end

      %i(hue hue2).each do |attr|
        it "calculates #{ attr }" do
          a = colour.send(attr)
          v[attr] ? a.round(1).must_be_close_to(v[attr], 0.100001) : a.must_be_nil
        end
      end

      ATTRS.each do |attr|
        it "calculates #{ attr }" do
          colour.send(attr).round(dp[v[attr]]).must_be_close_to v[attr], 0.002001
        end
      end

      it 'has working flag methods' do
        Mojo::Colour.capable?.must_equal true
        Mojo::Colour.colour = false
        Mojo::Colour.colour?.must_equal false
        Mojo::Colour.colour = true
        Mojo::Colour.colour?.must_equal true
      end

      it 'has colour methods' do
        colours.each do |c|
          ''.respond_to?(c).must_equal true
          :s.respond_to?(c).must_equal true
          [].respond_to?(c).must_equal true
          {}.respond_to?(c).wont_equal true
        end
      end

      it 'colours strings' do
        Mojo::Colour.colour = true

        colours.each_with_index do |c, i|
          str = 'foobar'
          result = "\e[0;#{ 30 + i }mfoobar\e[0m"
          intense_result = "\e[1;#{ 30 + i }mfoobar\e[0m"

          str.send(c).must_equal result
          str.must_equal 'foobar'

          str.send(c, true).must_equal intense_result
          str.must_equal 'foobar'

          str.send("#{ c }!").must_equal result
          str.must_equal result

          str = 'foobar'
          str.send("#{ c }!", true).must_equal intense_result
          str.must_equal intense_result
        end
      end

      it 'uncolour strings' do
        str = "\e[0;30mfoobar\e[0m"
        result = str.dup

        str.uncolour.must_equal 'foobar'
        str.must_equal result

        str.uncolour!.must_equal 'foobar'
        str.must_equal 'foobar'
      end

      it 'colours symbols' do
        Mojo::Colour.colour = true

        colours.each_with_index do |c, i|
          sym = :foobar
          result = "\e[0;#{ 30 + i }mfoobar\e[0m"
          intense_result = "\e[1;#{ 30 + i }mfoobar\e[0m"

          sym.send(c).must_equal result
          sym.must_equal :foobar

          sym.send(c, true).must_equal intense_result
          sym.must_equal :foobar

          sym.send("#{ c }!").must_equal :foobar
          sym.must_equal :foobar

          sym.send("#{ c }!", true).must_equal :foobar
          sym.must_equal :foobar
        end
      end

      it 'does not uncolour symbols' do
        sym = :foobar

        sym.uncolour.must_equal :foobar
        sym.must_equal :foobar

        sym.uncolour!.must_equal :foobar
        sym.must_equal :foobar
      end

      it 'colours arrays of strings and symbols' do
        Mojo::Colour.colour = true

        colours.each_with_index do |c, i|
          s = ['foobar', :foobar, nil, ['foobar', :foobar, nil]]
          t = ['foobar', :foobar, nil, ['foobar', :foobar, nil]]
          result = [
            "\e[0;#{ 30 + i }mfoobar\e[0m",
            "\e[0;#{ 30 + i }mfoobar\e[0m",
            nil,
            ["\e[0;#{ 30 + i }mfoobar\e[0m",
             "\e[0;#{ 30 + i }mfoobar\e[0m",
             nil]
          ]

          s.send(c).must_equal result
          s.must_equal t

          result[1] = :foobar
          result[3][1] = :foobar
          s.send("#{ c }!").must_equal result
          s.must_equal result
        end
      end

      it 'uncolours arrays of strings' do
        s = [
          "\e[0;30mfoobar\e[0m",
          :foobar,
          nil,
          ["\e[0;30mfoobar\e[0m",
           :foobar,
           nil]
        ]
        t = [
          "\e[0;30mfoobar\e[0m",
          :foobar,
          nil,
          ["\e[0;30mfoobar\e[0m",
           :foobar,
           nil]
        ]
        result = ['foobar', :foobar, nil, ['foobar', :foobar, nil]]

        s.uncolour.must_equal result
        s.must_equal t

        s.uncolour!.must_equal result
        s.must_equal result
      end

    end
  end
end
