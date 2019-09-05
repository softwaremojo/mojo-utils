# frozen_string_literal: true

using Rainbow

module Mojo
  module Console
    module Misc
      # Print methods
      def pm(obj, *options)
        methods = obj.methods
        methods -= Object.methods unless options.include? :more
        filter  = options.select { |opt| opt.is_a? Regexp }.first
        methods = methods.select { |name| name =~ filter } if filter

        data = methods.sort.map do |name|
          method = obj.method(name)
          if method.arity.positive?
            n = method.arity
            args = "(#{(1..n).map { |i| "arg#{i}" }.join(', ')})"
          elsif method.arity.negative?
            n = -method.arity
            args = "(#{(1..n).map { |i| "arg#{i}" }.join(', ')}, ...)"
          else
            args = '()'
          end
          klass = Regexp.last_match(1) if method.inspect.match?(/Method: (.*?)#/)
          [name.to_s, args, klass]
        end

        max_name = data.map { |item| item[0].size }.max
        max_args = data.map { |item| item[1].size }.max

        data.each do |item|
          print " #{item[0].to_s.rjust(max_name).yellow}"
          print item[1].ljust(max_args).blue
          print "   #{item[2].to_s.black}\n"
        end

        data.size
      end
    end
  end
end
