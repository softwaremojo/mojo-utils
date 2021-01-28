# frozen_string_literal: true

require 'test_helper'

module CoreExt
  module Object
    class TapUnlessTest < Mojo::Test
      setup do
        @foobar = Minitest::Mock.new

        @result = nil

        @block = ->(obj) {
          @foobar.baz
          @result = obj
        }
      end

      test 'is a method on all objects' do
        assert_respond_to ::Object.new, :tap_unless
        assert_respond_to ::Object, :tap_unless
      end

      context 'when the receiver is truthy' do
        setup do
          @objects = [true, '', 1, [], {}, 0, :foo]
        end

        test 'does not execute the block' do
          @objects.each do |object|
            object.tap_unless(&@block)

            assert_mock @foobar
            assert_nil @result
          end
        end

        test 'returns the receiver' do
          @objects.each do |object|
            assert_equal object.object_id, object.tap_unless(&@block).object_id
          end
        end
      end

      context 'when the receiver is falsey' do
        test 'executes the block' do
          [false, nil].each do |object|
            @foobar.expect :baz, :foobar
            object.tap_unless(&@block)

            assert_mock @foobar
          end
        end

        test 'returns the receiver' do
          @foobar.expect :baz, :foobar
          object = false

          assert_equal object.object_id, object.tap_unless(&@block).object_id
        end
      end

      context 'when the method argument evaluates truthily' do
        setup do
          @objects = [[1, :positive?], [[], :empty?], [{ foo: :bar }, :key?, :foo]]
        end

        test 'does not execute the block' do
          @objects.each do |object, *args|
            object.tap_unless(*args, &@block)

            assert_mock @foobar
            assert_nil @result
          end
        end

        test 'returns the value' do
          @objects.each do |object, *args|
            assert_equal object.object_id, object.tap_unless(*args, &@block).object_id
          end
        end
      end

      context 'when the method argument evaluates falsily' do
        setup do
          @objects = [[1, :negative?], [[], :any?], [{ foo: :bar }, :key?, :baz], [:foobar, nil]]
        end

        test 'executes the block' do
          @objects.each do |object, *args|
            @foobar.expect :baz, :foobar
            object.tap_unless(*args, &@block)

            assert_mock @foobar
            assert_equal object, @result
          end
        end

        test 'returns the receiver' do
          @objects.each do |object, *args|
            @foobar.expect :baz, :foobar
            assert_equal object.object_id, object.tap_unless(*args, &@block).object_id
          end
        end
      end

      context 'when the method argument is a lambda' do
        test 'executes the block if it evaluates falsily' do
          @foobar.expect :baz, :foobar
          'foo'.tap_unless(-> { length == 4 }, &@block)

          assert_mock @foobar
          assert_equal 'foo', @result
        end

        test 'does not execute the block if it evaluates truthily' do
          'foo'.tap_unless(-> { length == 3 }, &@block)

          assert_mock @foobar
          assert_nil @result
        end
      end

      context 'when the method is not defined' do
        test 'executes the block' do
          [[1, :foobar], [[], :foobar]].each do |object, *args|
            @foobar.expect :baz, :foobar
            object.tap_unless(*args, &@block)

            assert_mock @foobar
            assert_equal object, @result
          end
        end
      end

      context 'when the receiver is nil' do
        test 'does not execute the block when the argument is :nil?' do
          nil.tap_unless(:nil?, &@block)

          assert_mock @foobar
          assert_nil @result
        end
      end
    end
  end
end
