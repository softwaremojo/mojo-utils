# frozen_string_literal: true

module Mojo
  module Util
    def end_data(file = nil)
      file ||= caller_locations(1, 1)[0].path
      data = ::IO.binread(file).gsub("\r\n", "\n").split(/^__END__\n/, 2)
      data.pop if data.size == 2
    end

    def end_yaml(file = nil)
      data = ::YAML.load(end_data(file)) # rubocop:disable Security/YAMLLoad
      return data.with_indifferent_access if data.is_a? Hash
      data
    end
  end
end

TOPLEVEL_BINDING.eval('self').extend Mojo::Util
