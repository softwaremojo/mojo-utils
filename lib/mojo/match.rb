# :nodoc:
module Mojo
  # :nodoc:
  module Match

    def match(matches = {})
      matches.default_proc = matches.delete(:default_proc)
      (path = matches[yield]).kind_of?(Proc) ? path.call : path
    end

  end
end

include Mojo::Match
