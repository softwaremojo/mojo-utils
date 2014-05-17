require 'ostruct'

# :nodoc:
module Mojo
  # :nodoc:
  module Hash
    # :nodoc:
    module ToOstruct
      def to_ostruct
        ary = map do |k, v|
          if v.is_a? Hash
            [k, v.to_ostruct]
          elsif v.is_a? Array
            [k, v.map { |e| e.is_a?(Hash) ? e.to_ostruct : e }]
          else
            [k, v]
          end
        end

        OpenStruct.new ::Hash[ary]
      end
    end
  end
end

Hash.class_exec { include Mojo::Hash::ToOstruct }
