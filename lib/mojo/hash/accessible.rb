# :nodoc:
module Mojo
  # :nodoc:
  module Hash
    # :nodoc:
    module Accessible
      def method_missing(method)
        has_key?(method) ? self[method] : super
      end
    end
  end
end

Hash.class_exec { include Mojo::Hash::Accessible }
