module Mojo
  module Shouter
    module Refinements
      def any_complex_data_types?(values)
        values.any? do |v|
          case v
          when NilClass, FalseClass, TrueClass, Numeric, String, Symbol
            false
          else
            true
          end
        end
      end

      module_function :any_complex_data_types?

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
        def __shout(_depth = 0, key = false)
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
        delegate :any_complex_data_types?, to: :"Mojo::Shouter::Refinements"

        def __shout(depth = 0, *)
          nl = (depth.positive? or any_complex_data_types?(self)) ? "\n" : ""

          indent = !nl.empty?
          depth += 1
          first = true
          buffer = "[#{nl}"

          each do |obj|
            buffer << ", #{nl}" unless first
            buffer << "  " * depth if indent
            buffer << obj.__shout(depth)
            first = false
          end

          depth -= 1
          buffer << nl
          buffer << "  " * depth if indent
          buffer << "]"
        end
      end

      refine Hash do
        delegate :any_complex_data_types?, to: :"Mojo::Shouter::Refinements"

        def __shout(depth = 0, *)
          nl = (keys.count > 2 or any_complex_data_types?(values)) ? "\n" : ""

          indent = !nl.empty?
          depth += 1
          first = true
          buffer = "{ #{nl}"

          each do |key, val|
            buffer << ", #{nl}" unless first
            buffer << "  " * depth if indent
            buffer << key.__shout(depth, true)
            buffer << (key.is_a?(Symbol) ? ": " : " => ")
            buffer << val.__shout(depth)
            first = false
          end

          depth -= 1
          buffer << nl
          buffer << "  " * depth if indent
          buffer << " }"
        end
      end
    end
  end
end
