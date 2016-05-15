module Mojo
  module Util
    def read_end_data(file = nil)
      file ||= caller_locations(1, 1)[0].path
      data = ::IO.binread(file).gsub("\r\n", "\n").split(/^__END__\n/, 2)
      data.pop if data.size == 2
    end
  end
end

extend Mojo::Util
