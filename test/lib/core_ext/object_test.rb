# frozen_string_literal: true

require 'test_helper'

describe Object do
  describe 'eigenclass' do
    it 'is a method on all objects' do
      assert_respond_to Object.new, :eigenclass
      assert_respond_to Object, :eigenclass
      assert_respond_to Module, :eigenclass
    end

    it 'returns the singleton class of an object' do
      [Object, Object.new, Module, 'foo'].each do |obj|
        assert_raises(TypeError, "can't create instance of singleton class") do
          obj.eigenclass.new
        end
      end
    end
  end

  describe 'interesting_methods' do
    it 'is a method on all objects' do
      [:interesting_methods, :im].each do |method|
        assert_respond_to Object.new, method
        assert_respond_to Object, method
        assert_respond_to Module, method
      end
    end

    it 'returns sorted methods from a class' do
      expected = %i[bar_class_method class_var_reader]

      assert_equal expected, Bar.im
    end

    it 'returns sorted methods from an instance' do
      expected = %i[bar_instance_method bar_other_instance_method]

      assert_equal expected, Bar.new('bar').im
    end

    it 'returns sorted methods from an inherited class' do
      expected = %i[bar_class_method class_var_reader foo_class_method]

      assert_equal expected, Foo.im
    end

    it 'returns sorted methods from an inherited instance' do
      expected = %i[bar_instance_method bar_other_instance_method foo_instance_method]

      assert_equal expected, Foo.new('foo').im
    end

    it 'returns sorted methods from a module' do
      expected = %i[qux_class_method qux_instance_method]

      assert_equal expected, Qux.im
    end

    it 'returns sorted methods from an extended class' do
      expected = %i[bar_class_method class_var_reader foo_class_method qux_instance_method]

      assert_equal expected, QuxExtended.im
    end

    it 'returns sorted methods from an included class' do
      expected = %i[
        bar_instance_method bar_other_instance_method foo_instance_method qux_instance_method
      ]

      assert_equal expected, QuxIncluded.new('foobar').im
    end
  end

  describe 'tap_if' do
    before do
      @result = nil

      @block = ->(obj) {
        foobar.baz
        @result = obj
      }
    end

    it 'is a method on all objects' do
      assert_respond_to Object.new, :tap_if
      assert_respond_to Object, :tap_if
    end

    context 'when the receiver is truthy' do
      [true, '', 1, [], {}, 0, :foo].each do |type|
        it "taps #{type.inspect}" do
          foobar.expect :baz, :foobar
          type.tap_if(&@block)

          assert_mock foobar
          assert @result
        end
      end

      it 'returns the receiver' do
        foobar.expect :baz, :foobar
        obj = 'foobar'

        assert_equal obj.tap_if(&@block).object_id, obj.object_id
      end
    end

    context 'when the receiver is falsey' do
      [false, nil].each do |type|
        it "does not tap #{type.inspect}" do
          type.tap_if(&@block)

          assert_mock foobar
          refute @result
        end
      end

      it 'returns the receiver' do
        obj = false

        assert_equal obj.tap_if(&@block).object_id, obj.object_id
      end
    end

    context 'when the method argument evaluates truthily' do
      [[1, :positive?], [[], :empty?], [{ foo: :bar }, :key?, :foo]].each do |type, *args|
        it "taps #{type.inspect}.#{args.first}" do
          foobar.expect :baz, :foobar
          type.tap_if(*args, &@block)

          assert_mock foobar
          assert_equal type, @result
        end

        it 'returns the value' do
          foobar.expect :baz, :foobar

          assert_equal type.object_id, type.tap_if(*args, &@block).object_id
        end
      end
    end

    context 'when the method argument evaluates falsily' do
      [[1, :negative?], [[], :any?], [{ foo: :bar }, :key?, :baz]].each do |type, *args|
        it "does not tap #{type.inspect}.#{args.first}" do
          type.tap_if(*args, &@block)

          assert_mock foobar
          refute @result
        end

        it 'returns the value' do
          assert_equal type.object_id, type.tap_if(*args, &@block).object_id
        end
      end
    end

    context 'when the method is not defined' do
      [[1, :foobar], [[], :foobar]].each do |type, *args|
        it "does not tap #{type.inspect}.#{args.first}" do
          type.tap_if(*args, &@block)

          assert_mock foobar
          refute @result
        end
      end
    end
  end

  describe 'tap_unless' do
    before do
      @result = nil

      @block = ->(obj) {
        foobar.baz
        @result = obj
      }
    end

    it 'is a method on all objects' do
      assert_respond_to Object.new, :tap_unless
      assert_respond_to Object, :tap_unless
    end

    context 'when the receiver is truthy' do
      [true, '', 1, [], {}, 0, :foo].each do |type|
        it "does not tap #{type.inspect}" do
          type.tap_unless(&@block)

          assert_mock foobar
          refute @result
        end
      end

      it 'returns the receiver' do
        obj = 'foobar'

        assert_equal obj.tap_unless(&@block).object_id, obj.object_id
      end
    end

    context 'when the receiver is falsey' do
      [false, nil].each do |type|
        it "taps #{type.inspect}" do
          foobar.expect :baz, :foobar
          type.tap_unless(&@block)

          assert_mock foobar
        end
      end

      it 'returns the receiver' do
        foobar.expect :baz, :foobar
        obj = false

        assert_equal obj.tap_unless(&@block).object_id, obj.object_id
      end
    end

    context 'when the method argument evaluates truthily' do
      [[1, :positive?], [[], :empty?], [{ foo: :bar }, :key?, :foo]].each do |type, *args|
        it "does not tap #{type.inspect}.#{args.first}" do
          type.tap_unless(*args, &@block)

          assert_mock foobar
          refute @result
        end

        it 'returns the value' do
          assert_equal type.object_id, type.tap_unless(*args, &@block).object_id
        end
      end
    end

    context 'when the method argument evaluates falsily' do
      [[1, :negative?], [[], :any?], [{ foo: :bar }, :key?, :baz]].each do |type, *args|
        it "taps #{type.inspect}.#{args.first}" do
          foobar.expect :baz, :foobar
          type.tap_unless(*args, &@block)

          assert_mock foobar
          assert_equal type, @result
        end

        it 'returns the value' do
          foobar.expect :baz, :foobar

          assert_equal type.object_id, type.tap_unless(*args, &@block).object_id
        end
      end
    end

    context 'when the method is not defined' do
      [[1, :foobar], [[], :foobar]].each do |type, *args|
        it "taps #{type.inspect}.#{args.first}" do
          foobar.expect :baz, :foobar
          type.tap_unless(*args, &@block)

          assert_mock foobar
          assert_equal type, @result
        end
      end
    end
  end
end
