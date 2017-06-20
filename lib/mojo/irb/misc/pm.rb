# frozen_string_literal: true

module Mojo
  module IRB
    module Misc
      def pm(obj, *options) # Print methods
        methods = obj.methods
        methods -= Object.methods unless options.include? :more
        filter  = options.select { |opt| opt.is_a? Regexp }.first
        methods = methods.select { |name| name =~ filter } if filter

        data = methods.sort.collect do |name|
          method = obj.method(name)
          if method.arity.positive?
            n = method.arity
            args = "(#{(1..n).collect { |i| "arg#{i}" }.join(', ')})"
          elsif method.arity.negative?
            n = -method.arity
            args = "(#{(1..n).collect { |i| "arg#{i}" }.join(', ')}, ...)"
          else
            args = '()'
          end
          klass = Regexp.last_match(1) if method.inspect.match?(/Method: (.*?)#/)
          [name.to_s, args, klass]
        end

        max_name = data.collect { |item| item[0].size }.max
        max_args = data.collect { |item| item[1].size }.max

        data.each do |item|
          print " #{item[0].to_s.rjust(max_name).yellow}"
          print item[1].ljust(max_args).blue
          print "   #{item[2].black}\n"
        end

        data.size
      end
    end
  end
end
