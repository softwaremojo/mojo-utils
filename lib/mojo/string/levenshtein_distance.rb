# :nodoc:
module Mojo
  # :nodoc:
  module String
    # :nodoc:
    module LevenshteinDistance

      def levenshtein_distance(str)
        m = to_s.length
        n = str.to_s.length

        return m if n == 0
        return n if m == 0

        d = Array.new(m + 1) { Array.new(n + 1) }

        (0..m).each { |i| d[i][0] = i }
        (0..n).each { |j| d[0][j] = j }
        (1..n).each do |j|
          (1..m).each do |i|
            d[i][j] = if self[i - 1] == str[j - 1]  # adjust index into string
                        d[i - 1][j - 1]             # no operation required
                      else
                        [ d[i - 1][j    ] + 1,      # deletion
                          d[i    ][j - 1] + 1,      # insertion
                          d[i - 1][j - 1] + 1 ].min # substitution
                      end
          end
        end

        d[m][n]
      end

    end
  end
end

String.class_exec { include Mojo::String::LevenshteinDistance }
Symbol.class_exec { include Mojo::String::LevenshteinDistance }
