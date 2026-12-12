# encoding: utf-8
# frozen_string_literal: true

# Kept apart from lib/mojo.rb so the gemspec can read the version without
# loading Active Support and the core extensions.
module Mojo
  VERSION = '0.9.0'

  module_function

  def version
    VERSION
  end

  # The Ruby label in the console prompt. MRI shows the Nerd Font Ruby glyph
  # (U+E21E) instead of its name; other engines are spelled out, so a session
  # that isn't running MRI is obvious at a glance.
  def ruby_version
    [
      (RUBY_ENGINE == 'ruby' ? ' ' : RUBY_ENGINE),
      RUBY_ENGINE_VERSION
    ].compact.join(' ')
  end
end
