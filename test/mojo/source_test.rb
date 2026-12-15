# frozen_string_literal: true

require 'test_helper'

module Mojo
  class SourceTest < Test
    CLASSES = File.expand_path('../support/classes.rb', __dir__)

    # +true+ ignores its arguments, so the editor launch is a no-op.
    def source_for(...)
      Console::Source.stub(:editor, 'true') { Mojo.top_level.source_for(...) }
    end

    test 'finds an object method, a class method and an instance method' do
      [
        source_for(Foo.new(nil), :foo_instance_method),
        source_for(Foo, :foo_class_method),
        source_for(Foo, :foo_instance_method)
      ].each do |location|
        assert_equal CLASSES, location.first
        assert_kind_of Integer, location.last
      end
    end

    test 'returns nil for a method without Ruby source or a missing method' do
      assert_nil source_for(1, :+)
      assert_nil source_for(Foo, :no_such_method)
    end

    test "prefers Pry's editor, then $VISUAL, then $EDITOR" do
      Pry.config.stub(:editor, 'zed') do
        assert_equal 'zed', Console::Source.editor
      end

      Pry.config.stub(:editor, proc {}) do
        with_env('VISUAL' => '', 'EDITOR' => 'subl') do
          assert_equal 'subl', Console::Source.editor
        end
      end
    end

    private

    def with_env(values)
      saved = values.keys.index_with { ENV.fetch(it, nil) }
      values.each { |key, value| ENV[key] = value }
      yield
    ensure
      saved.each { |key, value| ENV[key] = value }
    end
  end
end
