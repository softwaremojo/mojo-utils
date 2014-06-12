# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Shell

      def clear
        system 'clear'
        defined?(::Rails) ? "Rails environment: #{ ::Rails.env }" : "No rails environment"
      end

    end
  end
end
