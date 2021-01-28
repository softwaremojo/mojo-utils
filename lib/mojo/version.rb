# frozen_string_literal: true

module Mojo
  VERSION = '0.7.7'

  module_function

  def version
    VERSION
  end

  def ruby_version
    [(RUBY_ENGINE == 'ruby' ? nil : RUBY_ENGINE), RUBY_VERSION].compact.join(' ')
  end
end
