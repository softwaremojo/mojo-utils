# frozen_string_literal: true

require 'shellwords'

module Mojo
  module Console
    # Jumps from the prompt to a method's definition in your editor.
    module Source
      # Opens the file and line where +object+ defines +method_name+, and
      # returns that location. Works for an object's methods, a class's own
      # methods and a module's instance methods. Returns nil when the method
      # is missing or has no Ruby source, such as one written in C.
      def source_for(object, method_name)
        location = Source.method_for(object, method_name)&.source_location
        return unless location

        editor = Source.editor
        system(*Shellwords.split(editor), "#{location[0]}:#{location[1]}") if editor
        location
      end

      class << self
        def method_for(object, method_name)
          if object.respond_to?(method_name, true)
            object.method(method_name)
          elsif object.is_a?(Module)
            object.instance_method(method_name) rescue nil
          end
        end

        # Pry's configured editor when it's a command, else $VISUAL or $EDITOR.
        # The location is passed as file:line, which Zed, Sublime Text and VS
        # Code's +code -g+ all understand.
        def editor
          pry_editor = ::Pry.config.editor if defined? ::Pry
          pry_editor = nil unless pry_editor.is_a?(String)

          [pry_editor, ENV.fetch('VISUAL', nil), ENV.fetch('EDITOR', nil)]
            .find(&:present?)
        end
      end
    end
  end
end

top_level.extend Mojo::Console::Source
