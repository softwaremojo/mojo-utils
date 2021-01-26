# frozen_string_literal: true

module Mojo
  module Shouter
    module Refinements
      COMPLEX_DATA_TYPE_PROC = ->(v) {
        case v
        when NilClass, FalseClass, TrueClass, Numeric, String, Symbol
          false
        else
          true
        end
      }

      refine Object do
        def __shout(depth = 0, *)
          as_json.__shout depth
        end
      end

      refine BigDecimal do
        def __shout(*)
          as_json
        end
      end

      refine Symbol do
        def __shout(_depth = 0, key: false)
          key ? as_json : inspect
        end
      end

      [NilClass, FalseClass, TrueClass, Numeric, String].each do |klass|
        refine klass do
          def __shout(*)
            inspect
          end
        end
      end

      refine Array do
        def new_lines?(depth)
          depth.positive? or any? { |v| COMPLEX_DATA_TYPE_PROC[v] }
        end

        def __shout(depth = 0, *)
          nl = new_lines?(depth) ? "\n" : ''

          indent = !nl.empty?
          depth += 1
          first = true
          buffer = "[#{nl}"

          each do |obj|
            buffer << ",#{' ' unless indent}#{nl}" unless first
            buffer << '  ' * depth if indent
            buffer << obj.__shout(depth)
            first = false
          end

          depth -= 1
          buffer << nl
          buffer << '  ' * depth if indent
          buffer << ']'
        end
      end

      refine Hash do
        def new_lines?(depth)
          depth.positive? or keys.count > 2 or any? do |k, v|
            COMPLEX_DATA_TYPE_PROC[k] or COMPLEX_DATA_TYPE_PROC[v]
          end
        end

        def __shout(depth = 0, *)
          nl = new_lines?(depth) ? "\n" : ''

          indent = !nl.empty?
          depth += 1
          first = true
          buffer = "{#{' ' unless indent}#{nl}"

          each do |key, val|
            buffer << ",#{' ' unless indent}#{nl}" unless first
            buffer << '  ' * depth if indent
            buffer << key.__shout(depth, key: true)
            buffer << (key.is_a?(Symbol) ? ': ' : ' => ')
            buffer << val.__shout(depth)
            first = false
          end

          depth -= 1
          buffer << nl
          buffer << '  ' * depth if indent
          buffer << "#{' ' unless indent}}"
        end
      end
    end
  end
end
