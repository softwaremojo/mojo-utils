# :nodoc:
module Mojo
  # :nodoc:
  module IRB
    # :nodoc:
    module Clipboard

      def copy(data)
        IO.popen('pbcopy', 'w') { |io| io.write(data) }
      end

    end
  end
end
